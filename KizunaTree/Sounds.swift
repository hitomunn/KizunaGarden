//
//  File.swift
//  KizunaGarden
//
//  Created by すさきひとむ on 2026/03/01.
//

import AVFoundation
@MainActor
final class SoundManager {
    static let instance = SoundManager()
    var player: AVAudioPlayer?
    
   
    func playSound(sound: String) {
        // プロジェクト内の音ファイルを探す
        guard let url = Bundle.main.url(forResource: sound, withExtension: "mp3") else {
            print("音ファイルが見つかりません: \(sound)")
            return
        }
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay() // 事前読み込みで遅延をなくす
            player?.play()
        } catch {
            print("再生エラー: \(error.localizedDescription)")
        }
    }
}
