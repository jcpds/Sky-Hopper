import AVFoundation

final class GameAudio {
    private var effects: [String: AVAudioPlayer] = [:]
    private var loop: AVAudioPlayer?
    private var loopName: String?

    static func loop(for level: Int) -> String {
        switch (level - 1) % 5 {
        case 1: return "menu_loop_castle"
        case 2: return "beach_loop"
        case 3: return "deep_forest_loop"
        default: return "forest_loop"
        }
    }

    init() {
        let cues = ["jump", "land", "coin", "poof", "uh_oh", "electric", "button", "game_over",
                    "helmet_ding", "helmet_break", "bubble_pickup", "bubble_pop",
                    "idle_greeting", "menu_click"]
        for name in cues {
            if let player = load(name) {
                player.enableRate = true
                player.prepareToPlay()
                effects[name] = player
            }
        }
    }

    func play(_ name: String, rate: Float = 1) {
        guard let player = effects[name] else { return }
        player.currentTime = 0
        player.rate = rate
        player.play()
    }

    func setLoop(_ name: String?, playing: Bool) {
        if loopName != name {
            loop?.stop()
            loopName = name
            loop = name.flatMap { load($0) }
            loop?.numberOfLoops = -1
        }
        if playing {
            if loop?.isPlaying == false { loop?.play() }
        } else {
            loop?.pause()
        }
    }

    private func load(_ name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav", subdirectory: "Audio") else {
            return nil
        }
        return try? AVAudioPlayer(contentsOf: url)
    }
}
