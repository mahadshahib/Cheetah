//
//  SoundPlayer.swift
//  Cheetah
//

import AVFoundation

final class SoundPlayer {

    static let sharedInstance = SoundPlayer()

    private var audioPlayer: AVAudioPlayer?

    private init() {}

    func playSound() {
        guard let path = Bundle.main.path(forResource: "1", ofType: "mp3") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        audioPlayer = try? AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
        audioPlayer?.numberOfLoops = -1
        audioPlayer?.play()
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
}
