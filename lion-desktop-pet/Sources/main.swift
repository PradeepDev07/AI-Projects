import AppKit

enum GrabStyle {
    case scruff
    case body
}

final class PetView: NSView {
    var currentFrame: CGImage? {
        didSet {
            if oldValue !== currentFrame {
                rebuildAlphaMask()
            }
        }
    }
    var facingRight = true

    private var alphaMaskData: Data?
    private var alphaMaskWidth = 0
    private var alphaMaskHeight = 0
    private var alphaMaskBytesPerRow = 0
    private var alphaMaskBytesPerPixel = 0
    private var alphaMaskOffset = 0
    var onClick: (() -> Void)?
    var onGrabStart: ((GrabStyle) -> Void)?
    var onDragMove: ((NSPoint, CGFloat) -> Void)?
    var onDragEnd: (() -> Void)?

    private var mouseDownPoint = NSPoint.zero
    private var windowStartPoint = NSPoint.zero
    private var lastMousePoint = NSPoint.zero
    private var didDrag = false
    private var selectedGrabStyle: GrabStyle = .body
    private var dragVelocityY: CGFloat = 0

    /// Transparent pixels should pass mouse events through to the app below.
    /// The mask is rebuilt only when the actual sprite frame changes.
    override func hitTest(_ point: NSPoint) -> NSView? {
        guard bounds.contains(point) else { return nil }
        guard let alphaMaskData,
              alphaMaskWidth > 0,
              alphaMaskHeight > 0,
              alphaMaskBytesPerPixel > 0,
              bounds.width > 0,
              bounds.height > 0 else {
            return super.hitTest(point)
        }

        let x = min(alphaMaskWidth - 1,
                    max(0, Int((point.x / bounds.width) * CGFloat(alphaMaskWidth))))
        let yFromBottom = min(alphaMaskHeight - 1,
                              max(0, Int((point.y / bounds.height) * CGFloat(alphaMaskHeight))))
        let y = alphaMaskHeight - 1 - yFromBottom
        let offset = y * alphaMaskBytesPerRow + x * alphaMaskBytesPerPixel + alphaMaskOffset
        guard offset >= 0, offset < alphaMaskData.count else { return nil }

        return alphaMaskData[offset] > 18 ? self : nil
    }

    private func rebuildAlphaMask() {
        alphaMaskData = nil
        alphaMaskWidth = 0
        alphaMaskHeight = 0
        alphaMaskBytesPerRow = 0
        alphaMaskBytesPerPixel = 0
        alphaMaskOffset = 0

        guard let image = currentFrame,
              let providerData = image.dataProvider?.data else {
            return
        }

        let bitmapInfo = image.bitmapInfo
        let alphaRawValue = bitmapInfo.rawValue & CGBitmapInfo.alphaInfoMask.rawValue
        guard let alphaInfo = CGImageAlphaInfo(rawValue: alphaRawValue) else { return }

        let bytesPerPixel = image.bitsPerPixel / 8
        guard bytesPerPixel > 0 else { return }

        let alphaOffset: Int
        let byteOrder = bitmapInfo.intersection(.byteOrderMask)
        let isLittleEndian = byteOrder == .byteOrder32Little || byteOrder == .byteOrder16Little
        switch alphaInfo {
        case .first, .premultipliedFirst:
            alphaOffset = isLittleEndian ? bytesPerPixel - 1 : 0
        case .last, .premultipliedLast:
            alphaOffset = isLittleEndian ? 0 : bytesPerPixel - 1
        case .alphaOnly:
            alphaOffset = 0
        default:
            // These images have no alpha channel; use normal rectangular hit testing.
            return
        }

        let data = providerData as Data
        let minimumBytes = image.bytesPerRow * max(0, image.height - 1) + image.width * bytesPerPixel
        guard data.count >= minimumBytes else { return }

        alphaMaskData = data
        alphaMaskWidth = image.width
        alphaMaskHeight = image.height
        alphaMaskBytesPerRow = image.bytesPerRow
        alphaMaskBytesPerPixel = bytesPerPixel
        alphaMaskOffset = alphaOffset
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.clear(bounds)
        guard let image = currentFrame else {
            let symbol = NSAttributedString(
                string: "🦁",
                attributes: [.font: NSFont.systemFont(ofSize: 76)]
            )
            let size = symbol.size()
            symbol.draw(at: NSPoint(x: (bounds.width - size.width) / 2,
                                    y: (bounds.height - size.height) / 2))
            return
        }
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
        lastMousePoint = mouseDownPoint
        windowStartPoint = window?.frame.origin ?? .zero
        didDrag = false
        let local = convert(event.locationInWindow, from: nil)
        // The head/neck occupies the upper-right region of the lion's transparent view.
        selectedGrabStyle = (local.y > bounds.height * 0.54 && local.x > bounds.width * 0.43) ? .scruff : .body
        dragVelocityY = 0
    }

    override func mouseDragged(with event: NSEvent) {
        let point = NSEvent.mouseLocation
        let dx = point.x - mouseDownPoint.x
        let dy = point.y - mouseDownPoint.y
        if hypot(dx, dy) > 5 && !didDrag {
            didDrag = true
            onGrabStart?(selectedGrabStyle)
        }
        if didDrag {
            dragVelocityY = point.y - lastMousePoint.y
            onDragMove?(NSPoint(x: windowStartPoint.x + dx, y: windowStartPoint.y + dy), dx)
        }
        lastMousePoint = point
    }

    override func mouseUp(with event: NSEvent) {
        if didDrag {
            onDragEnd?()
        } else {
            onClick?()
        }
    }
}

final class PetController: NSObject, NSApplicationDelegate {
    private let petSize: CGFloat = 144
    private let gravity: CGFloat = 1250
    private let landingDizzyThreshold: CGFloat = 380

    private let stateMachine = CharacterStateMachine()
    private let animator = SpriteAnimator()
    private let emotionEngine = EmotionEngine()
    private var cursorWasNearby = false
    private var lastMoodReported: PetEmotion = .calm
    private var lastObservedLevel = 1
    private var levelUpCelebrationPending = false

    private var window: NSWindow!
    private var petView: PetView!
    private var statusItem: NSStatusItem!
    private var chaseMenuItem: NSMenuItem!
    private var moodMenuItem: NSMenuItem!
    private var personalityDashboard: PersonalityDashboard!
    private var frames: [[CGImage]] = []
    private var interactionFrames: [[CGImage]] = []
    private var emotionFrames: [[CGImage]] = []
    private var rewardFrames: [[CGImage]] = []

    private var isDragging = false
    private var chaseEnabled = false
    private var facingRight = true
    private var posX: CGFloat = 300
    private var posY: CGFloat = 100
    private var velocityX: CGFloat = 0
    private var velocityY: CGFloat = 0
    private var fallStartY: CGFloat = 0
    private var fallDistance: CGFloat = 0
    private var jumpWindupRemaining: TimeInterval = 0
    private var hasLaunchedJump = false
    private var nextJumpAllowedAt: TimeInterval = 0
    private var nextRunAllowedAt: TimeInterval = 0
    private var nextAutomaticSleepAllowedAt: TimeInterval = 0

    // Window Buddy Mode is intentionally passive: it observes active apps and
    // window frames but never reads or changes another app's content.
    private let windowBuddyTracker = WindowBuddyTracker()
    private var windowBuddyEnabled = true
    private var windowBuddyMenuItem: NSMenuItem!
    private var windowBuddyTarget: WindowBuddyTarget?
    private var windowSupportTarget: WindowBuddyTarget?
    private var lastWindowBuddyRefresh: TimeInterval = 0
    private var lastTrackedWindowIdentifier: String?
    private var pendingWindowReaction = false
    private var nextPerchReactionAt: TimeInterval = 0
    private var windowHopStart: CGPoint?
    private var windowHopEnd: CGPoint?
    private var windowHopElapsed: TimeInterval = 0
    private var windowHopDuration: TimeInterval = 1

    private var lastTick = ProcessInfo.processInfo.systemUptime

    private var state: CharacterState { stateMachine.current }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        _ = loadSprites()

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
        window.animationBehavior = .none

        petView = PetView(frame: NSRect(x: 0, y: 0, width: petSize, height: petSize))
        petView.onClick = { [weak self] in self?.triggerHappy() }
        petView.onGrabStart = { [weak self] style in self?.beginGrab(style) }
        petView.onDragMove = { [weak self] origin, dx in
            guard let self else { return }
            self.isDragging = true
            self.posX = origin.x
            self.posY = origin.y
            self.facingRight = dx >= 0
            self.window.setFrameOrigin(origin)
        }
        petView.onDragEnd = { [weak self] in self?.releaseGrab() }

        window.contentView = petView
        window.orderFrontRegardless()
        personalityDashboard = PersonalityDashboard()
        lastObservedLevel = emotionEngine.level
        setupMenuBar()
        transition(to: .idle, duration: 2)

        Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func loadSprites() -> Bool {
        if let url = Bundle.main.url(forResource: "spritesheet", withExtension: "png") {
            do {
                frames = try SpriteSheetLoader.load(url: url, columns: 4, rows: 6, edgeInset: 2)
            } catch {
                NSLog("LionPet base sprite invalid; using native placeholder: %@", error.localizedDescription)
            }
        } else {
            NSLog("LionPet: no character artwork installed yet; using native placeholder.")
        }

        if let interactionURL = Bundle.main.url(forResource: "lionpet_interaction_atlas", withExtension: "png", subdirectory: "Animations") {
            do {
                interactionFrames = try SpriteSheetLoader.load(url: interactionURL, columns: 8, rows: 5, edgeInset: 3)
                NSLog("LionPet: loaded 5 interaction animations.")
            } catch {
                NSLog("LionPet interaction atlas invalid; using safe fallback: %@", error.localizedDescription)
            }
        } else {
            NSLog("LionPet: interaction atlas missing; carry/fall animations will use safe fallback.")
        }

        if let emotionURL = Bundle.main.url(forResource: "lionpet_emotions_atlas", withExtension: "png", subdirectory: "Animations") {
            do {
                emotionFrames = try SpriteSheetLoader.load(url: emotionURL, columns: 8, rows: 4, edgeInset: 2)
                NSLog("LionPet: loaded 4 emotion animations.")
            } catch {
                NSLog("LionPet emotion atlas invalid; using existing sprites: %@", error.localizedDescription)
            }
        } else {
            NSLog("LionPet: emotion atlas missing; mood logic will use original sprites until artwork is supplied.")
        }

        if let rewardURL = Bundle.main.url(forResource: "lionpet_rewards_atlas", withExtension: "png", subdirectory: "Animations") {
            do {
                rewardFrames = try SpriteSheetLoader.load(url: rewardURL, columns: 8, rows: 4, edgeInset: 2)
                NSLog("LionPet: loaded 4 reward and progression animations.")
            } catch {
                NSLog("LionPet reward atlas invalid; existing emotion animations will be used: %@", error.localizedDescription)
            }
        } else {
            NSLog("LionPet reward atlas missing; reward animations will use safe emotion fallbacks.")
        }
        return true
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "🦁"
        statusItem.button?.toolTip = "LionPet • Calm"
        let menu = NSMenu()
        moodMenuItem = NSMenuItem(title: "Mood: Calm", action: nil, keyEquivalent: "")
        moodMenuItem.isEnabled = false
        menu.addItem(moodMenuItem)
        let personalityItem = NSMenuItem(title: "Personality & Levels…", action: #selector(showPersonality), keyEquivalent: "p")
        personalityItem.target = self
        menu.addItem(personalityItem)

        let careMenu = NSMenu()
        for food in PetFood.allCases {
            let item = NSMenuItem(
                title: "Feed \(food.title) (\(food.goldCost) gold)",
                action: #selector(feedPet(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = food.rawValue
            careMenu.addItem(item)
        }
        careMenu.addItem(.separator())
        let goldGiftItem = NSMenuItem(title: "Give Gold Gift (20 gold)", action: #selector(giveGoldGift), keyEquivalent: "")
        goldGiftItem.target = self
        careMenu.addItem(goldGiftItem)
        let careItem = NSMenuItem(title: "Care & Rewards", action: nil, keyEquivalent: "")
        careItem.submenu = careMenu
        menu.addItem(careItem)
        menu.addItem(.separator())
        chaseMenuItem = NSMenuItem(title: "Chase Cursor", action: #selector(toggleChase), keyEquivalent: "")
        chaseMenuItem.target = self
        menu.addItem(chaseMenuItem)
        windowBuddyMenuItem = NSMenuItem(title: "Window Buddy Mode", action: #selector(toggleWindowBuddy), keyEquivalent: "")
        windowBuddyMenuItem.target = self
        windowBuddyMenuItem.state = .on
        menu.addItem(windowBuddyMenuItem)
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

    /// Keeps the state timer in sync with a non-looping sprite clip.
    private func transitionToOneShot(_ next: CharacterState, extraHold: TimeInterval = 0.12) {
        let clip = AnimationLibrary.clip(for: next, hasRewardsAtlas: !rewardFrames.isEmpty)
        transition(to: next, duration: clip.playbackDuration + max(0, extraHold))
    }

    private func beginLanding(on screen: NSRect) {
        posY = screen.minY
        velocityY = 0
        velocityX = 0
        jumpWindupRemaining = 0
        hasLaunchedJump = false
        window.setFrameOrigin(NSPoint(x: posX, y: posY))
        transitionToOneShot(.land)
    }

    private func beginGrab(_ style: GrabStyle) {
        chaseEnabled = false
        chaseMenuItem?.state = .off
        isDragging = true
        velocityX = 0
        velocityY = 0
        jumpWindupRemaining = 0
        hasLaunchedJump = false
        windowHopStart = nil
        windowHopEnd = nil
        windowSupportTarget = nil
        emotionEngine.petGrabbed()
        transition(to: style == .scruff ? .scruffCarry : .bodyGrab)
    }

    private func releaseGrab() {
        guard isDragging else { return }
        isDragging = false
        velocityX = 0
        fallStartY = posY
        let floorY = window.screen?.visibleFrame.minY ?? NSScreen.main?.visibleFrame.minY ?? 0
        fallDistance = max(0, posY - floorY)
        velocityY = 0
        jumpWindupRemaining = 0
        hasLaunchedJump = false
        emotionEngine.petReleased(afterFallDistance: Double(fallDistance))

        if fallDistance > 24 {
            transition(to: .fall)
        } else {
            transitionToOneShot(.land)
        }
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(max(now - lastTick, 0), 1.0 / 30.0)
        lastTick = now
        if state == .sleep {
            emotionEngine.recoverWhileSleeping(by: dt)
        } else {
            emotionEngine.advance(by: dt)
        }
        updateDesktopAwareness()
        if windowBuddyEnabled && now - lastWindowBuddyRefresh >= 0.9 {
            lastWindowBuddyRefresh = now
            refreshWindowBuddyTarget(now: now)
        }
        guard let screen = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame else { return }

        if levelUpCelebrationPending,
           !isDragging,
           ![.sleep, .wake, .fall, .land, .jump, .dizzy, .scruffCarry, .bodyGrab, .windowHop].contains(state) {
            levelUpCelebrationPending = false
            transitionToOneShot(emotionEngine.level >= 5 ? .levelUp : .excited, extraHold: 0.35)
        }

        if !isDragging,
           state != .sleep,
           emotionEngine.current == .sleepy,
           state != .fall,
           state != .jump,
           state != .land,
           state != .dizzy,
           state != .scruffCarry,
           state != .bodyGrab,
           state != .windowHop {
            startSleeping(for: 18)
        }

        if !isDragging {
            if state == .sleep {
                // Sleep is a resting state, not a short random animation.
                // Minimum sleep time must pass, and low energy can extend the nap.
                _ = stateMachine.advance(by: dt)
                if stateMachine.timeRemaining <= 0 && emotionEngine.energy >= 0.80 {
                    velocityX = 0
                    emotionEngine.finishSleeping()
                    transitionToOneShot(.wake, extraHold: 0.12)
                }
            } else if state == .wake {
                if stateMachine.advance(by: dt) {
                    velocityX = 0
                    transition(to: .idle, duration: 1.8)
                }
            } else if state == .fall {
                velocityY -= gravity * dt
                posY += velocityY * dt
                if posY <= screen.minY {
                    fallDistance = max(fallDistance, fallStartY - screen.minY)
                    beginLanding(on: screen)
                }
                window.setFrameOrigin(NSPoint(x: posX, y: posY))
            } else if state == .jump {
                // Hold the crouch frame briefly before applying upward force.
                if jumpWindupRemaining > 0 {
                    jumpWindupRemaining = max(0, jumpWindupRemaining - dt)
                    if jumpWindupRemaining == 0 {
                        hasLaunchedJump = true
                        velocityY = 560
                        velocityX = facingRight ? 60 : -60
                    }
                } else {
                    if !hasLaunchedJump {
                        hasLaunchedJump = true
                        velocityY = 560
                        velocityX = facingRight ? 60 : -60
                    }
                    velocityY -= gravity * dt * 0.72
                    posY += velocityY * dt
                    posX += velocityX * dt
                    clampHorizontalPosition(to: screen)
                    if posY <= screen.minY {
                        fallDistance = 0
                        beginLanding(on: screen)
                    }
                }
                window.setFrameOrigin(NSPoint(x: posX, y: posY))
            } else if state == .land || state == .dizzy {
                if stateMachine.advance(by: dt) {
                    if state == .land && fallDistance >= landingDizzyThreshold {
                        transitionToOneShot(.dizzy)
                    } else {
                        velocityX = 0
                        transition(to: .idle, duration: 1.8)
                    }
                }
            } else if chaseEnabled && state != .happy && state != .sleep {
                updateChase()
            } else if windowBuddyEnabled, let target = windowBuddyTarget, state != .sleep {
                updateWindowBuddyMotion(dt: dt, now: now, target: target)
            } else if stateMachine.advance(by: dt) {
                pickNextState()
            }

            if state != .fall && state != .jump && state != .land && state != .dizzy {
                posX += velocityX * dt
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
        }

        let displayState = state == .idle ? visualState(for: emotionEngine.current) : state
        let isRewardState = [.eat, .goldGift, .levelUp, .heartBurst].contains(displayState)
        let renderedState = isRewardState && rewardFrames.isEmpty ? .excited : displayState
        let clip = AnimationLibrary.clip(for: renderedState, hasRewardsAtlas: !rewardFrames.isEmpty)
        let frameIndex = animator.advance(state: renderedState, by: dt)
        let selectedFrames: [[CGImage]]
        switch clip.sheet {
        case .original: selectedFrames = frames
        case .interactions: selectedFrames = interactionFrames
        case .emotions: selectedFrames = emotionFrames
        case .rewards: selectedFrames = rewardFrames
        }
        if selectedFrames.indices.contains(clip.row),
           selectedFrames[clip.row].indices.contains(frameIndex) {
            petView.currentFrame = selectedFrames[clip.row][frameIndex]
        } else if frames.indices.contains(0), frames[0].indices.contains(0) {
            petView.currentFrame = frames[0][0]
        } else {
            petView.currentFrame = nil
        }
        petView.facingRight = facingRight
        petView.needsDisplay = true
    }

    private func visualState(for emotion: PetEmotion) -> CharacterState {
        switch emotion {
        case .calm: return .idle
        case .curious: return .curious
        case .happy: return .happy
        case .excited: return .excited
        case .pouty: return .pouty
        case .sleepy: return .sleep
        case .startled: return .startled
        case .dizzy: return .dizzy
        }
    }

    private func updateDesktopAwareness() {
        let mouse = NSEvent.mouseLocation
        let petCenter = NSPoint(x: posX + petSize / 2, y: posY + petSize / 2)
        let distance = hypot(mouse.x - petCenter.x, mouse.y - petCenter.y)

        // Hysteresis prevents repeated enter/leave reactions around one boundary.
        if isDragging {
            if cursorWasNearby {
                emotionEngine.cursorLeftPersonalSpace()
            }
            cursorWasNearby = false
        } else if !cursorWasNearby && distance < 175 {
            cursorWasNearby = true
            emotionEngine.cursorEnteredPersonalSpace()
        } else if cursorWasNearby && distance > 255 {
            cursorWasNearby = false
            emotionEngine.cursorLeftPersonalSpace()
        }

        if emotionEngine.level > lastObservedLevel {
            lastObservedLevel = emotionEngine.level
            levelUpCelebrationPending = true
        }
        personalityDashboard?.update(emotionEngine.snapshot())
        if emotionEngine.current != lastMoodReported {
            lastMoodReported = emotionEngine.current
            let moodTitle = "Mood: " + emotionEngine.current.rawValue.capitalized
            moodMenuItem?.title = moodTitle
            statusItem?.button?.toolTip = "LionPet • " + emotionEngine.current.rawValue.capitalized
        }
    }

    private func updateChase() {
        let targetX = NSEvent.mouseLocation.x - petSize / 2
        let difference = targetX - posX
        if abs(difference) > 28 {
            transition(to: .chase, duration: 0.25)
            facingRight = difference > 0
            velocityX = facingRight ? 110 : -110
        } else {
            velocityX = 0
            transition(to: .idle, duration: 0.5)
        }
    }

    private func refreshWindowBuddyTarget(now: TimeInterval) {
        // The lion must not remain suspended when the exact window beneath its
        // paws is closed, minimized, or otherwise removed from the on-screen list.
        if let supportTarget = windowSupportTarget,
           !windowBuddyTracker.isVisible(supportTarget),
           !isDragging,
           state != .fall,
           state != .land,
           state != .jump,
           state != .windowHop {
            beginFallFromLostWindow()
            return
        }

        guard let target = windowBuddyTracker.currentTarget() else {
            windowBuddyTarget = nil
            lastTrackedWindowIdentifier = nil
            pendingWindowReaction = false
            if windowHopStart != nil {
                windowHopStart = nil
                windowHopEnd = nil
                transition(to: .idle, duration: 1.0)
            }
            return
        }

        let changedWindow = target.identifier != lastTrackedWindowIdentifier
        windowBuddyTarget = target
        if changedWindow && !isDragging {
            lastTrackedWindowIdentifier = target.identifier
            // Never interrupt a fall, jump, landing, nap or an in-progress hop.
            // The arrival reaction plays as soon as the current action finishes.
            pendingWindowReaction = true
            windowBuddyMenuItem?.title = "Window Buddy Mode — \(target.applicationName)"
            nextPerchReactionAt = now + Double.random(in: 16...24)
        } else if !isDragging {
            // Keep the destination fresh when the user moves or resizes a window.
            windowBuddyTarget = target
        }
    }

    private func beginFallFromLostWindow() {
        guard !isDragging, state != .fall, state != .land else { return }

        let floorY = window.screen?.visibleFrame.minY ?? NSScreen.main?.visibleFrame.minY ?? 0
        fallStartY = posY
        fallDistance = max(0, fallStartY - floorY)
        velocityX = 0
        velocityY = 0
        jumpWindupRemaining = 0
        hasLaunchedJump = false
        windowHopStart = nil
        windowHopEnd = nil
        windowSupportTarget = nil
        transition(to: .fall)
    }

    private func updateWindowBuddyMotion(dt: TimeInterval, now: TimeInterval, target: WindowBuddyTarget) {
        // Let petting and app-switch reactions finish before moving to the next perch.
        switch state {
        case .curious, .happy, .excited, .startled, .pouty:
            // Reactions get their full one-shot playback before movement resumes.
            guard stateMachine.advance(by: dt) else { return }
        default:
            break
        }

        if pendingWindowReaction && windowHopStart == nil {
            pendingWindowReaction = false
            transitionToOneShot(.curious, extraHold: 0.25)
            return
        }

        if let start = windowHopStart, let end = windowHopEnd {
            windowHopElapsed = min(windowHopDuration, windowHopElapsed + dt)
            let progress = CGFloat(min(1, windowHopElapsed / max(0.01, windowHopDuration)))
            let eased = progress * progress * (3 - 2 * progress)
            let arc = CGFloat(sin(Double(progress) * Double.pi) * 54)
            posX = start.x + (end.x - start.x) * eased
            posY = start.y + (end.y - start.y) * eased + arc
            facingRight = end.x >= start.x
            window.setFrameOrigin(NSPoint(x: posX, y: posY))

            if progress >= 1 {
                posX = end.x
                posY = end.y
                windowHopStart = nil
                windowHopEnd = nil
                velocityX = 0
                velocityY = 0
                windowSupportTarget = target
                transition(to: .perch, duration: Double.random(in: 5...9))
                nextPerchReactionAt = now + Double.random(in: 18...28)
            }
            return
        }

        let destination = target.perchOrigin(petSize: CGSize(width: petSize, height: petSize))
        let dx = destination.x - posX
        let dy = destination.y - posY
        let distance = hypot(dx, dy)

        if distance > 105 {
            windowSupportTarget = nil
            windowHopStart = CGPoint(x: posX, y: posY)
            windowHopEnd = destination
            windowHopElapsed = 0
            windowHopDuration = min(1.5, max(0.65, TimeInterval(distance / 260)))
            facingRight = dx >= 0
            velocityX = 0
            velocityY = 0
            transition(to: .windowHop, duration: windowHopDuration)
            return
        }

        if distance > 7 {
            let step = min(distance, CGFloat(76 * dt))
            posX += (dx / distance) * step
            posY += (dy / distance) * step
            facingRight = abs(dx) > 3 ? dx >= 0 : facingRight
            velocityX = 0
            if state != .windowWalk {
                windowSupportTarget = target
                transition(to: .windowWalk, duration: nil)
            }
            window.setFrameOrigin(NSPoint(x: posX, y: posY))
        } else {
            posX = destination.x
            posY = destination.y
            velocityX = 0
            velocityY = 0
            windowSupportTarget = target
            if state != .perch {
                transition(to: .perch, duration: Double.random(in: 5...9))
                nextPerchReactionAt = now + Double.random(in: 18...28)
            } else if now >= nextPerchReactionAt {
                transitionToOneShot(.curious, extraHold: 0.25)
                nextPerchReactionAt = now + Double.random(in: 18...28)
            }
            window.setFrameOrigin(NSPoint(x: posX, y: posY))
        }
    }

    private func pickNextState() {
        let now = ProcessInfo.processInfo.systemUptime
        switch Int.random(in: 0..<100) {
        case 0..<34:
            velocityX = 0
            transition(to: .idle, duration: Double.random(in: 1.8...3.2))
        case 34..<72:
            facingRight = Bool.random()
            velocityX = facingRight ? 48 : -48
            transition(to: .walk, duration: Double.random(in: 2.0...3.8))
        case 72..<82:
            if now >= nextRunAllowedAt && emotionEngine.energy > 0.45 {
                nextRunAllowedAt = now + 7
                facingRight = Bool.random()
                velocityX = facingRight ? 100 : -100
                transition(to: .run, duration: Double.random(in: 1.0...1.7))
            } else {
                velocityX = 0
                transition(to: .idle, duration: Double.random(in: 1.2...2.2))
            }
        case 82..<86:
            if now >= nextJumpAllowedAt && emotionEngine.energy > 0.45 {
                nextJumpAllowedAt = now + 18
                triggerJump()
            } else {
                velocityX = 0
                transition(to: .idle, duration: Double.random(in: 1.2...2.2))
            }
        case 86..<94:
            velocityX = 0
            transitionToOneShot(.curious)
        default:
            velocityX = 0
            if now >= nextAutomaticSleepAllowedAt {
                // Give the pet a proper rest and avoid immediately repeating
                // the sit-down / sleep / wake transition after a short nap.
                nextAutomaticSleepAllowedAt = now + 120
                startSleeping(for: Double.random(in: 24...34))
            } else {
                transition(to: .idle, duration: Double.random(in: 1.8...3.0))
            }
        }
    }

    private func triggerHappy() {
        guard emotionEngine.petTapped() else { return }
        velocityX = 0
        let reaction: CharacterState = emotionEngine.level >= 7 && emotionEngine.affection >= 0.95
            ? .heartBurst
            : .happy
        transitionToOneShot(reaction, extraHold: 0.25)
    }

    @objc private func feedPet(_ sender: NSMenuItem) {
        guard let rawValue = sender.representedObject as? String,
              let food = PetFood(rawValue: rawValue),
              emotionEngine.feed(food) else {
            NSSound.beep()
            return
        }
        velocityX = 0
        transitionToOneShot(emotionEngine.level >= 2 ? .eat : .happy, extraHold: 0.25)
    }

    @objc private func giveGoldGift() {
        guard emotionEngine.giveGoldGift() else {
            NSSound.beep()
            return
        }
        velocityX = 0
        transitionToOneShot(emotionEngine.level >= 3 ? .goldGift : .excited, extraHold: 0.3)
    }

    private func clampHorizontalPosition(to screen: NSRect) {
        let rightEdge = screen.maxX - petSize
        if posX < screen.minX {
            posX = screen.minX
            facingRight = true
            velocityX = abs(velocityX)
        } else if posX > rightEdge {
            posX = rightEdge
            facingRight = false
            velocityX = -abs(velocityX)
        }
        window.setFrameOrigin(NSPoint(x: posX, y: posY))
    }

    @objc private func showPersonality() {
        personalityDashboard.show()
        personalityDashboard.update(emotionEngine.snapshot())
    }

    @objc private func toggleChase() {
        chaseEnabled.toggle()
        chaseMenuItem.state = chaseEnabled ? .on : .off
        if !chaseEnabled {
            velocityX = 0
            transition(to: .idle, duration: 1.5)
        } else {
            windowHopStart = nil
            windowHopEnd = nil
        }
    }

    @objc private func toggleWindowBuddy() {
        windowBuddyEnabled.toggle()
        windowBuddyMenuItem.state = windowBuddyEnabled ? .on : .off
        windowBuddyMenuItem.title = "Window Buddy Mode"
        windowHopStart = nil
        windowHopEnd = nil
        if windowBuddyEnabled {
            lastWindowBuddyRefresh = 0
        } else {
            windowBuddyTarget = nil
            windowSupportTarget = nil
            lastTrackedWindowIdentifier = nil
            pendingWindowReaction = false
            velocityX = 0
            windowHopStart = nil
            windowHopEnd = nil
            transition(to: .idle, duration: 1.2)
        }
    }

    private func startSleeping(for minimumDuration: TimeInterval) {
        chaseEnabled = false
        chaseMenuItem?.state = .off
        velocityX = 0
        velocityY = 0
        jumpWindupRemaining = 0
        hasLaunchedJump = false
        windowHopStart = nil
        windowHopEnd = nil
        emotionEngine.beginSleeping()
        transition(to: .sleep, duration: max(1, minimumDuration))
    }

    @objc private func triggerSleep() {
        guard !isDragging else { return }
        startSleeping(for: 18)
    }

    @objc private func triggerJump() {
        guard !isDragging && state != .jump else { return }
        chaseEnabled = false
        chaseMenuItem?.state = .off
        velocityX = 0
        velocityY = 0
        fallDistance = 0
        jumpWindupRemaining = 0.18
        hasLaunchedJump = false
        windowHopStart = nil
        windowHopEnd = nil
        windowSupportTarget = nil
        nextJumpAllowedAt = ProcessInfo.processInfo.systemUptime + 18
        emotionEngine.markPlaySession()
        transition(to: .jump)
    }

    @objc private func resetPosition() {
        guard let screen = NSScreen.main?.visibleFrame else { return }
        posX = screen.midX - petSize / 2
        posY = screen.minY
        velocityX = 0
        velocityY = 0
        fallDistance = 0
        jumpWindupRemaining = 0
        hasLaunchedJump = false
        windowHopStart = nil
        windowHopEnd = nil
        windowSupportTarget = nil
        window.setFrameOrigin(NSPoint(x: posX, y: posY))
        transition(to: .idle, duration: 1.5)
    }

    @objc private func quitApp() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = PetController()
app.delegate = delegate
app.run()
