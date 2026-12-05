import AppKit

final class PersonalityDashboard {
    private let panel: NSPanel
    private let moodLabel = NSTextField(labelWithString: "Mood: Calm")
    private let levelLabel = NSTextField(labelWithString: "Level 1")
    private let xpLabel = NSTextField(labelWithString: "0 / 100 XP")
    private let affectionLabel = NSTextField(labelWithString: "Affection")
    private let boredomLabel = NSTextField(labelWithString: "Boredom")
    private let energyLabel = NSTextField(labelWithString: "Energy")
    private let happinessLabel = NSTextField(labelWithString: "Happiness")
    private let xpBar = NSProgressIndicator()
    private let affectionBar = NSLevelIndicator()
    private let boredomBar = NSLevelIndicator()
    private let energyBar = NSLevelIndicator()
    private let happinessBar = NSLevelIndicator()

    init() {
        panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 390),
            styleMask: [.titled, .closable, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        panel.title = "LionPet Personality"
        panel.isReleasedWhenClosed = false
        panel.center()

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        let title = NSTextField(labelWithString: "Your lion's personality")
        title.font = .boldSystemFont(ofSize: 17)
        stack.addArrangedSubview(title)
        moodLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        stack.addArrangedSubview(moodLabel)
        levelLabel.font = .systemFont(ofSize: 15, weight: .bold)
        stack.addArrangedSubview(levelLabel)
        xpBar.isIndeterminate = false
        xpBar.minValue = 0
        xpBar.maxValue = 1
        xpBar.style = .bar
        xpBar.controlSize = .regular
        xpBar.widthAnchor.constraint(equalToConstant: 280).isActive = true
        stack.addArrangedSubview(xpBar)
        stack.addArrangedSubview(xpLabel)

        addMetric(label: affectionLabel, bar: affectionBar, to: stack)
        addMetric(label: happinessLabel, bar: happinessBar, to: stack)
        addMetric(label: energyLabel, bar: energyBar, to: stack)
        addMetric(label: boredomLabel, bar: boredomBar, to: stack)

        let hint = NSTextField(wrappingLabelWithString: "Pet, play and spend time nearby to build affection and earn experience. Rest restores energy; long periods alone can make your lion pout.")
        hint.font = .systemFont(ofSize: 11)
        hint.textColor = .secondaryLabelColor
        stack.addArrangedSubview(hint)

        panel.contentView?.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: panel.contentView!.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: panel.contentView!.trailingAnchor, constant: -18),
            stack.topAnchor.constraint(equalTo: panel.contentView!.topAnchor, constant: 18)
        ])
    }

    private func addMetric(label: NSTextField, bar: NSLevelIndicator, to stack: NSStackView) {
        stack.addArrangedSubview(label)
        bar.minValue = 0
        bar.maxValue = 100
        bar.warningValue = 30
        bar.criticalValue = 15
        bar.levelIndicatorStyle = .continuousCapacity
        bar.widthAnchor.constraint(equalToConstant: 280).isActive = true
        stack.addArrangedSubview(bar)
    }

    func show() {
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func update(_ snapshot: PetPersonalitySnapshot) {
        moodLabel.stringValue = "Current mood: " + snapshot.emotion.rawValue.capitalized
        levelLabel.stringValue = "Lion Level " + String(snapshot.level)
        xpLabel.stringValue = "\(snapshot.experience) / \(snapshot.experienceToNextLevel) XP to next level"
        xpBar.doubleValue = min(1, Double(snapshot.experience) / Double(max(1, snapshot.experienceToNextLevel)))
        affectionLabel.stringValue = "Affection  \(Int(snapshot.affection * 100))%"
        happinessLabel.stringValue = "Happiness  \(Int(snapshot.happiness * 100))%"
        energyLabel.stringValue = "Energy  \(Int(snapshot.energy * 100))%"
        boredomLabel.stringValue = "Boredom  \(Int(snapshot.boredom * 100))%"
        affectionBar.doubleValue = snapshot.affection * 100
        happinessBar.doubleValue = snapshot.happiness * 100
        energyBar.doubleValue = snapshot.energy * 100
        boredomBar.doubleValue = snapshot.boredom * 100
    }
}
