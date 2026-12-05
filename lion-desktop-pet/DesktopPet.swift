import Cocoa

final class PetView: NSView {
    var currentFrame: CGImage?
    var facingRight = true
    var onClick: (() -> Void)?
    var onDragMove: ((NSPoint) -> Void)?
    var onDragEnd: (() -> Void)?

    private var mouseDownPoint = NSPoint.zero
    private var windowStartPoint = NSPoint.zero
    private var didDrag = false

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext,
              let image = currentFrame else { return }
        context.clear(bounds)
        context.interpolationQuality = .none
        context.saveGState()
        if !facingRight {
            context.translateBy(x: bounds.width, y: 0)
            context.scaleBy(x: -1, y: 1)
        }
        context.draw(image, in: bounds)
        context.restoreGState()
    }

    override func mouseDown(with event: NSEvent) {
        mouseDownPoint = NSEvent.mouseLocation
        windowStartPoint = window?.frame.origin ?? .zero
        didDrag = false
    }

    override func mouseDragged(with event: NSEvent) {
        let point = NSEvent.mouseLocation
        let dx = point.x - mouseDownPoint.x
        let dy = point.y - mouseDownPoint.y
        if hypot(dx, dy) > 4 { didDrag = true }
        onDragMove?(NSPoint(x: windowStartPoint.x + dx, y: windowStartPoint.y + dy))
    }

    override func mouseUp(with event: NSEvent) {
        if didDrag { onDragEnd?() } else { onClick?() }
    }
}

final class PetController: NSObject, NSApplicationDelegate {
    private enum PetState { case idle, walk, run, jump, sleep, happy, chase }
    private let columns = 4
    private let rows = 6
    private let petSize: CGFloat = 144
    private var window: NSWindow!
    private var petView: PetView!
    private var statusItem: NSStatusItem!
    private var chaseMenuItem: NSMenuItem!
    private var frames: [[CGImage]] = []
    private var state: PetState = .idle
    private var chaseEnabled = false
    private var isDragging = false
    private var facingRight = true
    private var posX: CGFloat = 300
    private var posY: CGFloat = 100
    private var velocityX: CGFloat = 0
    private var velocityY: CGFloat = 0
    private var frameIndex = 0
    private var animationElapsed: CGFloat = 0
    private var stateRemaining: CGFloat = 2

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        guard loadSprites() else {
            NSLog("LionPet: Could not load Resources/spritesheet.png")
            NSApp.terminate(nil)
            return
        }
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        posX = screen.midX - petSize / 2
        posY = screen.minY

        window = NSWindow(
            contentRect: NSRect(x: posX, y: posY, width: petSize, height: petSize),
            styleMask: [.borderless], backing: .buffered, defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]

        petView = PetView(frame: NSRect(x: 0, y: 0, width: petSize, height: petSize))
        petView.onClick = { [weak self] in self?.triggerHappy() }
        petView.onDragMove = { [weak self] origin in
            guard let self else { return }
            self.isDragging = true
            self.velocityY = 0
            self.posX = origin.x
            self.posY = origin.y
            self.window.setFrameOrigin(origin)
        }
        petView.onDragEnd = { [weak self] in
            self?.isDragging = false
            self?.state = .idle
            self?.stateRemaining = 1.5
        }
        window.contentView = petView
        window.orderFrontRegardless()
        setupMenuBar()

        Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick(dt: 1.0 / 60.0)
        }
    }

    private func loadSprites() -> Bool {
        guard let url = Bundle.main.url(forResource: "spritesheet", withExtension: "png"),
              let image = NSImage(contentsOf: url),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return false
        }
        let cellWidth = cgImage.width / columns
        let cellHeight = cgImage.height / rows
        frames = (0..<rows).map { row in
            (0..<columns).compactMap { col in
                cgImage.cropping(to: CGRect(
                    x: col * cellWidth, y: row * cellHeight,
                    width: cellWidth, height: cellHeight
                ))
            }
        }
        return frames.count == rows && frames.allSatisfy { $0.count == columns }
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "🦁"
        let menu = NSMenu()
        chaseMenuItem = NSMenuItem(title: "Chase Cursor", action: #selector(toggleChase), keyEquivalent: "")
        chaseMenuItem.target = self
        menu.addItem(chaseMenuItem)
        let sleepItem = NSMenuItem(title: "Sleep", action: #selector(triggerSleep), keyEquivalent: "")
        sleepItem.target = self
        menu.addItem(sleepItem)
        let jumpItem = NSMenuItem(title: "Jump", action: #selector(triggerJump), keyEquivalent: "")
        jumpItem.target = self
        menu.addItem(jumpItem)
        let resetItem = NSMenuItem(title: "Reset Position", action: #selector(resetPosition), keyEquivalent: "")
        resetItem.target = self
        menu.addItem(resetItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Quit LionPet", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        statusItem.menu = menu
    }

    private func tick(dt: CGFloat) {
        guard let screen = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame else { return }
        let floorY = screen.minY
        if !isDragging {
            if chaseEnabled && state != .happy && state != .sleep {
                updateChase()
            } else {
                stateRemaining -= dt
                if stateRemaining <= 0 { pickNextState() }
            }
            if posY > floorY || velocityY > 0 {
                velocityY -= 0.45
                posY += velocityY
                if posY <= floorY {
                    posY = floorY
                    velocityY = 0
                    if state == .jump {
                        state = .idle
                        stateRemaining = 1.2
                    }
                }
            }
            posX += velocityX
            if posX < screen.minX {
                posX = screen.minX
                facingRight = true
                velocityX = abs(velocityX)
            } else if posX > screen.maxX - petSize {
                posX = screen.maxX - petSize
                facingRight = false
                velocityX = -abs(velocityX)
            }
            window.setFrameOrigin(NSPoint(x: posX, y: posY))
        }

        let fps: CGFloat = (state == .run || state == .chase) ? 10 : (state == .sleep ? 3 : 6)
        animationElapsed += dt
        if animationElapsed >= 1.0 / fps {
            animationElapsed = 0
            frameIndex = state == .sleep ? min(frameIndex + 1, columns - 1) : (frameIndex + 1) % columns
        }

        let row: Int
        var col = frameIndex
        switch state {
        case .idle: row = 0
        case .walk: row = 1
        case .run, .chase: row = 2
        case .jump:
            row = 3
            col = velocityY > 5 ? 0 : (velocityY > 1 ? 1 : (velocityY > -5 ? 2 : 3))
        case .sleep: row = 4
        case .happy: row = 5
        }
        petView.facingRight = facingRight
        petView.currentFrame = frames[row][col]
        petView.needsDisplay = true
    }

    private func updateChase() {
        let targetX = NSEvent.mouseLocation.x - petSize / 2
        let difference = targetX - posX
        if abs(difference) > 24 {
            state = .chase
            facingRight = difference > 0
            velocityX = facingRight ? 3.8 : -3.8
        } else {
            state = .idle
            velocityX = 0
        }
    }

    private func pickNextState() {
        frameIndex = 0
        switch Int.random(in: 0..<100) {
        case 0..<30:
            state = .idle
            velocityX = 0
            stateRemaining = CGFloat.random(in: 2...4.5)
        case 30..<65:
            state = .walk
            facingRight = Bool.random()
            velocityX = facingRight ? 1.5 : -1.5
            stateRemaining = CGFloat.random(in: 2.5...5.5)
        case 65..<80:
            state = .run
            facingRight = Bool.random()
            velocityX = facingRight ? 3.4 : -3.4
            stateRemaining = CGFloat.random(in: 1.5...3)
        case 80..<90:
            triggerJump()
        default:
            state = .sleep
            velocityX = 0
            stateRemaining = CGFloat.random(in: 6...12)
        }
    }

    private func triggerHappy() {
        state = .happy
        velocityX = 0
        frameIndex = 0
        stateRemaining = 1.6
    }

    @objc private func toggleChase() {
        chaseEnabled.toggle()
        chaseMenuItem.state = chaseEnabled ? .on : .off
        if !chaseEnabled {
            state = .idle
            velocityX = 0
            stateRemaining = 1.5
        }
    }

    @objc private func triggerSleep() {
        chaseEnabled = false
        chaseMenuItem.state = .off
        state = .sleep
        velocityX = 0
        frameIndex = 0
        stateRemaining = 15
    }

    @objc private func triggerJump() {
        state = .jump
        velocityY = 9.5
        velocityX = facingRight ? 2 : -2
        frameIndex = 0
        stateRemaining = 2
    }

    @objc private func resetPosition() {
        guard let screen = NSScreen.main?.visibleFrame else { return }
        posX = screen.midX - petSize / 2
        posY = screen.minY
        velocityX = 0
        velocityY = 0
        window.setFrameOrigin(NSPoint(x: posX, y: posY))
    }

    @objc private func quitApp() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = PetController()
app.delegate = delegate
app.run()
