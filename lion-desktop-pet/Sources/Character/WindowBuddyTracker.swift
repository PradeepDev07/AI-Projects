import AppKit
import CoreGraphics

/// A visible, ordinary application window and a safe place for the pet to perch.
struct WindowBuddyTarget {
    let identifier: String
    let applicationName: String
    let windowRect: CGRect
    let screenVisibleFrame: CGRect
    let ownerPID: Int32
    let windowNumber: Int

    func perchOrigin(petSize: CGSize) -> CGPoint {
        let leftLimit = max(screenVisibleFrame.minX, windowRect.minX + 10)
        let rightLimit = min(screenVisibleFrame.maxX - petSize.width,
                             windowRect.maxX - petSize.width - 10)
        let desiredX = windowRect.midX - petSize.width / 2
        let x = rightLimit >= leftLimit
            ? min(max(desiredX, leftLimit), rightLimit)
            : min(max(windowRect.minX, screenVisibleFrame.minX),
                  screenVisibleFrame.maxX - petSize.width)

        // Keep the lion's feet just over the top edge, without covering most
        // of the title bar. Clamp away from the menu bar and screen edge.
        let desiredY = windowRect.maxY - 24
        let y = min(max(desiredY, screenVisibleFrame.minY),
                    screenVisibleFrame.maxY - petSize.height)
        return CGPoint(x: x, y: y)
    }
}

/// Uses public workspace notifications and the on-screen window list only.
/// It does not request Accessibility permission or inspect application content.
final class WindowBuddyTracker {
    private let ownProcessID = ProcessInfo.processInfo.processIdentifier
    private var lastExternalApplication: NSRunningApplication?
    private var activationObserver: NSObjectProtocol?

    init() {
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self,
                  let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  application.processIdentifier != self.ownProcessID else {
                return
            }
            self.lastExternalApplication = application
        }
        lastExternalApplication = NSWorkspace.shared.frontmostApplication
    }

    deinit {
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
        }
    }

    /// Confirms that the exact window currently supporting the pet still exists
    /// in the on-screen window list. A different active app/window is not a substitute.
    func isVisible(_ target: WindowBuddyTarget) -> Bool {
        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return false
        }

        return windowList.contains { entry in
            guard
                let ownerPID = (entry[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value,
                ownerPID == target.ownerPID,
                let windowNumber = (entry[kCGWindowNumber as String] as? NSNumber)?.intValue,
                windowNumber == target.windowNumber,
                (entry[kCGWindowLayer as String] as? NSNumber)?.intValue == 0,
                let alpha = (entry[kCGWindowAlpha as String] as? NSNumber)?.doubleValue
            else {
                return false
            }
            return alpha > 0.15
        }
    }

    func currentTarget() -> WindowBuddyTarget? {
        let frontmost = NSWorkspace.shared.frontmostApplication
        let application = frontmost?.processIdentifier == ownProcessID
            ? lastExternalApplication
            : (frontmost ?? lastExternalApplication)

        guard let application,
              application.processIdentifier != ownProcessID else {
            return nil
        }

        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return nil
        }

        let mainScreen = NSScreen.screens.first(where: { screen in
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else {
                return false
            }
            return number.uint32Value == CGMainDisplayID()
        }) ?? NSScreen.screens.first

        guard let mainScreen else { return nil }
        let mainScreenTop = mainScreen.frame.maxY

        // CGWindowList is ordered front-to-back. Select the first sizeable,
        // opaque, normal-layer window belonging to the active external app.
        for entry in windowList {
            guard
                let ownerPID = (entry[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value,
                ownerPID == application.processIdentifier,
                (entry[kCGWindowLayer as String] as? NSNumber)?.intValue == 0,
                let alpha = (entry[kCGWindowAlpha as String] as? NSNumber)?.doubleValue,
                alpha > 0.15,
                let boundsDictionary = entry[kCGWindowBounds as String] as? NSDictionary,
                let cgBounds = CGRect(dictionaryRepresentation: boundsDictionary as CFDictionary),
                cgBounds.width >= 280,
                cgBounds.height >= 140
            else {
                continue
            }

            let appKitBounds = CGRect(
                x: cgBounds.minX,
                y: mainScreenTop - cgBounds.maxY,
                width: cgBounds.width,
                height: cgBounds.height
            )

            let screen = NSScreen.screens.first(where: { $0.frame.intersects(appKitBounds) }) ?? mainScreen
            let visibleIntersection = appKitBounds.intersection(screen.visibleFrame)
            guard !visibleIntersection.isNull,
                  visibleIntersection.width >= 220,
                  visibleIntersection.height >= 100 else {
                continue
            }

            let windowNumber = (entry[kCGWindowNumber as String] as? NSNumber)?.intValue ?? 0
            let appID = application.bundleIdentifier ?? application.localizedName ?? "application"
            return WindowBuddyTarget(
                identifier: "\(appID):\(windowNumber)",
                applicationName: application.localizedName ?? appID,
                windowRect: appKitBounds,
                screenVisibleFrame: screen.visibleFrame,
                ownerPID: ownerPID,
                windowNumber: windowNumber
            )
        }

        return nil
    }
}
