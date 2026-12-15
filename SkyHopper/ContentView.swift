import SwiftUI
import SpriteKit
import UIKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var audio = GameAudio()
    @State private var screen: Screen = .home
    @State private var coins = 0
    @State private var currentLevel = 1
    @State private var bestCoins = UserDefaults.standard.integer(forKey: "SkyHopperBestCoins")
    @State private var gameID = UUID()
    @State private var paused = false
    @State private var scene: RunnerScene?

    private enum Screen: Equatable { case home, instructions, bonus, playing, gameOver }

    var body: some View {
        ZStack {
            Color(red: 0.09, green: 0.15, blue: 0.28).ignoresSafeArea()
            switch screen {
            case .home:
                Image("ForestSky")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                VStack(spacing: 10) {
                    Text("SKY HOPPER").font(.largeTitle.bold()).foregroundStyle(.white)
                    Text("Best coins: \(bestCoins)").foregroundStyle(.yellow)
                    Button("Play") { startGame() }.buttonStyle(.borderedProminent)
                    Button("Bonus Game") { open(.bonus) }.buttonStyle(.bordered)
                    Button("How to Play") { open(.instructions) }.buttonStyle(.bordered)
                    controlsGuide
                }
                .padding(.horizontal, 34)
                .padding(.vertical, 18)
                .background(.black.opacity(0.50), in: RoundedRectangle(cornerRadius: 22))
                .preferredColorScheme(.dark)
            case .instructions:
                VStack(spacing: 18) {
                    Text("How to Play").font(.largeTitle.bold())
                    controlsGuide
                    Text("Stomp enemies and crates. Crates can hold coins, bubbles, or helmets.")
                    Button("Back") { returnHome() }
                }.foregroundStyle(.white).padding()
            case .bonus:
                VStack(spacing: 18) {
                    Text("Bonus Game").font(.largeTitle.bold())
                    Text("Coming soon")
                    Button("Back") { returnHome() }.buttonStyle(.bordered)
                }.foregroundStyle(.white).padding()
            case .playing:
                ZStack(alignment: .top) {
                    if let scene {
                        RunnerView(scene: scene)
                            .id(gameID)
                            .ignoresSafeArea()
                    }
                    HStack(spacing: 12) {
                        coinCounter

                        Text("Level \(currentLevel) · \(RunnerScene.environmentName(for: currentLevel))")
                            .font(.headline)
                            .monospacedDigit()
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(
                                .black.opacity(0.62),
                                in: Capsule()
                            )

                        Spacer()

                        Button(paused ? "Resume" : "Pause") {
                            togglePause()
                        }
                        .buttonStyle(.borderedProminent)
                    }.foregroundStyle(.white).padding()
                    if paused {
                        VStack(spacing: 14) {
                            Text("PAUSED").font(.largeTitle.bold())
                            controlsGuide
                            HStack {
                                Button("Resume") { togglePause() }
                                Button("Restart") { startGame() }
                                Button("Main Menu") { returnHome() }
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(20).background(.black.opacity(0.88), in: RoundedRectangle(cornerRadius: 18))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            case .gameOver:
                VStack(spacing: 18) {
                    Text("GAME OVER").font(.largeTitle.bold())
                    coinCounter
                    Text("Reached Level \(currentLevel)")
                    Text("Best coins: \(bestCoins)")
                    Button("Play Again") { startGame() }.buttonStyle(.borderedProminent)
                    Button("Main Menu") { returnHome() }.buttonStyle(.bordered)
                }.foregroundStyle(.white)
            }
        }
        .onAppear { updateAudio() }
        .onChange(of: screen) { _ in updateAudio() }
        .onChange(of: currentLevel) { _ in updateAudio() }
        .onChange(of: paused) { _ in updateAudio() }
        .onChange(of: scenePhase) { phase in
            if phase != .active && screen == .playing {
                paused = true
                scene?.resetInput()
                scene?.isPaused = true
            }
            updateAudio()
        }
        .onDisappear { audio.setLoop(nil, playing: false) }
    }

    private var coinCounter: some View {
        HStack(spacing: 6) {
            Image("StarCoin")
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
            Text("\(coins)").monospacedDigit()
        }
        .font(.headline)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.black.opacity(0.62), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Coins collected")
        .accessibilityValue(Text("\(coins)"))
    }

    private var controlsGuide: some View {
        VStack(spacing: 3) {
            Text("Controls").font(.subheadline.bold())
            Text("Keyboard: Hold A/D or ←/→ to move. Press Space to jump.")
            Text("Touch or mouse: Hold ◀/▶ to move. Tap or click Jump.")
            Text("Jump again in midair to double jump.")
        }
        .font(.footnote)
        .multilineTextAlignment(.center)
        .foregroundStyle(.white)
    }

    private func open(_ destination: Screen) {
        audio.play(screen == .home ? "menu_click" : "button")
        screen = destination
    }

    private func updateAudio() {
        let name: String?
        switch screen {
        case .home, .instructions, .bonus: name = "menu_loop"
        case .playing: name = GameAudio.loop(for: currentLevel)
        case .gameOver: name = nil
        }
        audio.setLoop(name, playing: scenePhase == .active && !paused)
    }

    private func startGame() {
        audio.play(screen == .home ? "menu_click" : "button")
        scene?.isPaused = true
        paused = false
        coins = 0
        currentLevel = 1
        let newScene = RunnerScene(size: CGSize(width: 844, height: 390))
        newScene.scaleMode = .resizeFill
        newScene.onCoinsChanged = { value in
            DispatchQueue.main.async { [weak newScene] in
                guard let newScene, self.scene === newScene else { return }
                coins = value
            }
        }
        newScene.onLevelChanged = { value in
            DispatchQueue.main.async { [weak newScene] in
                guard let newScene,
                      self.scene === newScene else {
                    return
                }

                currentLevel = value
            }
        }
        newScene.onGameOver = { value in
            DispatchQueue.main.async { [weak newScene] in
                guard let newScene, self.scene === newScene else { return }
                coins = value
                if value > bestCoins {
                    bestCoins = value
                    UserDefaults.standard.set(value, forKey: "SkyHopperBestCoins")
                }
                audio.play("game_over")
                scene = nil
                screen = .gameOver
            }
        }
        scene = newScene
        gameID = UUID()
        screen = .playing
    }

    private func togglePause() {
        audio.play("button")
        paused.toggle()
        scene?.resetInput()
        scene?.isPaused = paused
    }

    private func returnHome() {
        audio.play("button")
        scene?.isPaused = true
        scene = nil
        paused = false
        screen = .home
    }
}

private struct RunnerView: UIViewRepresentable {
    let scene: RunnerScene

    func makeUIView(context: Context) -> KeyboardGameView {
        let view = KeyboardGameView()
        view.ignoresSiblingOrder = true
        view.isMultipleTouchEnabled = true
        view.presentScene(scene)
        return view
    }

    func updateUIView(_ view: KeyboardGameView, context: Context) {
        if view.scene !== scene { view.presentScene(scene) }
        if view.window != nil && !view.isFirstResponder && !scene.isPaused {
            view.becomeFirstResponder()
        }
    }
}

private final class KeyboardGameView: SKView {
    override var canBecomeFirstResponder: Bool { true }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { becomeFirstResponder() }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !isFirstResponder { becomeFirstResponder() }
        super.touchesBegan(touches, with: event)
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        let unhandled = handle(presses, pressed: true)
        if !unhandled.isEmpty { super.pressesBegan(unhandled, with: event) }
    }

    override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        let unhandled = handle(presses, pressed: false)
        if !unhandled.isEmpty { super.pressesEnded(unhandled, with: event) }
    }

    override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        let unhandled = handle(presses, pressed: false)
        if !unhandled.isEmpty { super.pressesCancelled(unhandled, with: event) }
    }

    private func handle(_ presses: Set<UIPress>, pressed: Bool) -> Set<UIPress> {
        guard let runner = scene as? RunnerScene else { return presses }
        return presses.filter { press in
            guard let code = press.key?.keyCode else { return true }
            return !runner.handleKey(code, pressed: pressed)
        }
    }
}
