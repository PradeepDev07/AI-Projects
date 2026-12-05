import AppKit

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
    private let columns = 4
    private let rows = 6
    private let petSize: CGFloat = 144

    private let stateMachine = CharacterStateMachine()
    private let animator = SpriteAnimator()

    private var window: NSWindow!
    private var petView: PetView!
    private var statusItem: NSStatusItem!
    private var chaseMenuItem: NSMenuItem!
    private var frames: [[CGImage]] = []

    private var isDragging = false
    private var chaseEnabled = false
    private var facingRight = true
    private var posX: CGFloat = 300
    private var posY: CGFloat = 100
    private var velocityX: CGFloat = 0
    private var velocityY: CGFloat = 0

    private var lastTick = ProcessInfo.processInfo.systemUptime

    private var state: CharacterState { stateMachine.current }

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
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.animationBehavior = .none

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
            guard let self else { return }
            self.isDragging = false
            self.transition(to: .idle, duration: 1.5)
        }

        window.contentView = petView
        window.orderFrontRegardless()
        setupMenuBar()
        transition(to: .idle, duration: 2)

        Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func loadSprites() -> Bool {
        guard let url = Bundle.main.url(forResource: "spritesheet", withExtension: "png") else {
            return false
        }
        do {
            frames = try SpriteSheetLoader.load(url: url, columns: columns, rows: rows)
            return true
        } catch {
            NSLog("LionPet sprite error: %@", error.localizedDescription)
            return false
        }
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

    private func transition(to next: CharacterState, duration: TimeInterval? = nil) {
        if stateMachine.transition(to: next, duration: duration) {
            animator.reset(for: next)
        } else if let duration {
            stateMachine.setDuration(duration)
        }
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(max(now - lastTick, 0), 1.0 / 15.0)
        lastTick = now
        guard let screen = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame else { return }

        if !isDragging {
            if chaseEnabled && state != .happy && state != .sleep {
                updateChase()
            } else if stateMachine.advance(by: dt) {
                pickNextState()
            }

            if posY > screen.minY || velocityY > 0 {
                velocityY -= 0.45
                posY += velocityY
                if posY <= screen.minY {
                    posY = screen.minY
                    velocityY = 0
                    if state == .jump {
                        transition(to: .idle, duration: 1.2)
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

        let frameIndex = animator.advance(state: state, by: dt)
        let clip = AnimationLibrary.clip(for: state)
        guard frames.indices.contains(clip.row),
              frames[clip.row].indices.contains(frameIndex) else { return }
        petView.facingRight = facingRight
        petView.currentFrame = frames[clip.row][frameIndex]
        petView.needsDisplay = true
    }

    private func updateChase() {
        let targetX = NSEvent.mouseLocation.x - petSize / 2
        let difference = targetX - posX
        if abs(difference) > 24 {
            transition(to: .chase, duration: 0.25)
            facingRight = difference > 0
            velocityX = facingRight ? 3.8 : -3.8
        } else {
            velocityX = 0
            transition(to: .idle, duration: 0.5)
        }
    }

    private func pickNextState() {
        switch Int.random(in: 0..<100) {
        case 0..<30:
            velocityX = 0
            transition(to: .idle, duration: Double.random(in: 2...4.5))
        case 30..<65:
            facingRight = Bool.random()
            velocityX = facingRight ? 1.5 : -1.5
            transition(to: .walk, duration: Double.random(in: 2.5...5.5))
        case 65..<80:
            facingRight = Bool.random()
            velocityX = facingRight ? 3.4 : -3.4
            transition(to: .run, duration: Double.random(in: 1.5...3))
        case 80..<90:
            triggerJump()
        default:
            velocityX = 0
            transition(to: .sleep, duration: Double.random(in: 6...12))
        }
    }

    private func triggerHappy() {
        velocityX = 0
        transition(to: .happy, duration: 1.6)
    }

    @objc private func toggleChase() {
        chaseEnabled.toggle()
        chaseMenuItem.state = chaseEnabled ? .on : .off
        if !chaseEnabled {
            velocityX = 0
            transition(to: .idle, duration: 1.5)
        }
    }

    @objc private func triggerSleep() {
        chaseEnabled = false
        chaseMenuItem.state = .off
        velocityX = 0
        transition(to: .sleep, duration: 15)
    }

    @objc private func triggerJump() {
        velocityY = 9.5
        velocityX = facingRight ? 2 : -2
        transition(to: .jump, duration: 2)
    }

    @objc private func resetPosition() {
        guard let screen = NSScreen.main?.visibleFrame else { return }
        posX = screen.midX - petSize / 2
        posY = screen.minY
        velocityX = 0
        velocityY = 0
        window.setFrameOrigin(NSPoint(x: posX, y: posY))
        transition(to: .idle, duration: 1.5)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = PetController()
app.delegate = delegate
app.run()
