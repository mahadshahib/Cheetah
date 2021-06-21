 import Foundation
 import AVFoundation
 
class SoundPlayer {
 
    // Singleton in order to access the player from 'everywhere'
    class var sharedInstance : SoundPlayer {
        struct Static {
            static let instance : SoundPlayer = SoundPlayer()
        }
        return Static.instance
    }
 
    // Properties
    var error:NSError?
    var audioPlayer = AVAudioPlayer()
    let soundURL = Bundle.main.path(forResource: "20", ofType: "mp3")
    //let soundURL = NSURL(string:"/System/Library/Audio/UISounds/sms-received1.caf") // Working too
 
    init() {
        
        try! AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .mixWithOthers)
        try! AVAudioSession.sharedInstance().setActive(true)
 
        audioPlayer = try! AVAudioPlayer(contentsOf: URL(fileURLWithPath: soundURL!))
        audioPlayer.numberOfLoops = -1
     //   audioPlayer.volume = 0.0
        audioPlayer.play()
    }
 
    func playSound() {
        audioPlayer.play()
    }
    func stop() {
       
    }
}
