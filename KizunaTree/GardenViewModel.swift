//
//  GardenViewModel.swift
//  KizunaTree
//
//  Created by すさきひとむ on 2026/02/26.
//

import SwiftUI
import Combine

@MainActor class GardenViewModel: ObservableObject {

    // 保存用のキー
    private let QUESTIONS_KEY = "kizuna_questions_data"
    private let USER_SETTINGS_KEY = "kizuna_user_settings"
    
    var hasPendingMessagesForMe: Bool {
        guard let current = currentUser else { return false }
        
        // 全ての質問の中から：
        // 1. 送信者が自分ではない（相手が送ったもの）
        // 2. まだ回答されていない
        // この条件に合うものが1つでもあれば true
        return questions.contains { $0.receiverID == current.id && !$0.isAnswered }
    }
    
   
    
    @Published var appState: AppState = .home // 最初はホーム画面
   
    @Published var currentUser: UserProfile? = nil
    
    @Published var selectedAlbumFilter: Mood? = nil // nilなら「全部」
    
    @Published var isSetupCompleted = false {
        didSet { saveSettings() } // 設定完了フラグが変わったら保存
    }
    
    @Published var questions: [QuestionBud] = [] {
        didSet { saveQuestions() } // 配列が更新されるたびに自動保存
    }
    
    
    
    
    @Published var inputText: String = ""
    @Published var currentHint: String = ""
    @Published var selectedMood: Mood = .happy
    
    // 💡 UserProfile型を使いつつ、初期化時にIDを発行
    @Published var userA = UserProfile(name: "", icon: "person.fill") {
        didSet { saveSettings() }
    }
    
    @Published var userB = UserProfile(name: "", icon: "person.wave.2.fill") {
        didSet { saveSettings() }
    }
    
    var isGardenFull: Bool {
        return questions.count >= 24
    }
    
    @Published var showFullGardenCelebration: Bool = false // お祝い表示フラグ
    
    @Published var isShowingTutorial: Bool = false // 初回のみ true にする
    
    // 問いかけ
    // GardenViewModel.swift 内
    let dailyPrompts = [
        "What made you smile the most today?",
        "What's a small goal you'd like to achieve this week?",
        "What would you like to eat with me this weekend?",
        "Tell me about a small happiness you found recently.",
        "If you could go anywhere right now, where would it be?",
        "What's a song that matches your mood today?"
    ]
    
    init() {
        loadData()
        // すでにセットアップ済みならhome、そうでなければsetupへ
        //self.appState = isSetupCompleted ? .home : .setup
        
        // ✅ 修正後：起動時は「絶対に」ホーム画面からスタート
        self.appState = .home
    }
    
//    func startApp() {
//        withAnimation(.spring()) {
//            if isSetupCompleted {
//                // セットアップ済みならイントロを飛ばしてログインへ
//                self.appState = .login
//            } else {
//                // 初めてならイントロダクションへ
//                self.appState = .introduction
//            }
//        }
//    }
    
    
     func plantBud() {
        guard let user = currentUser else { return }
         
        
         
         guard !isGardenFull else { return } // 満タンなら実行しない
         
        
         
        
         let partnerID = (user.id == userA.id) ? userB.id : userA.id
         
        // 💡 重なりを防ぐための新しい座標計算
        let newPosition = findEmptySpace()
        
         let newBud = QuestionBud(
            id: UUID(),               // 1. id
            senderID: user.id,         // 2. senderID
            senderName: user.name,     // 3. senderName
            receiverID: partnerID,     // 4. receiverID
            text: inputText,           // 5. text
            mood: selectedMood,        // 6. mood
            positionX: Double(newPosition.x), // 7. positionX
            positionY: Double(newPosition.y)  // 8. positionY
            // answer, isAnswered, date は初期値があるので省略OK
         )
         // 💡 芽を植える音を鳴らす！
         SoundManager.instance.playSound(sound: "Onoma-Pop04-3(Low-Dry) (mp3cut.net)")
         
         questions.append(newBud)

         
         // 💡 24個目（満タン）を植えた瞬間にフラグをオンにする
         if questions.count >= 24 {
             withAnimation(.spring()) {
                 showFullGardenCelebration = true
             }
         }
         //フラグの条件を審査した後にquestionsにプラス1してるから、24個植えても23になる
        // questions.append(newBud)

        inputText = ""
    }
    
    // 💡 空いているスペースを探すロジック
    private func findEmptySpace() -> CGPoint {
        let gridSize: CGFloat = 120
        let screenWidth = UIScreen.main.bounds.width
        
        // 1. 最大で何列入るか計算（左右に最低でも 40pt ずつは空けると仮定）
        let maxContentWidth = screenWidth - 80
        let columns = Int(maxContentWidth / gridSize)
        let rows = Int(500 / gridSize)
        
        // 💡 2. 左右の余白を等しくするための「開始地点」を計算
        // 全体の幅から、お花が並ぶ合計幅を引いて、残りを半分にする
        let totalGridWidth = CGFloat(columns) * gridSize
        let sideMargin = (screenWidth - totalGridWidth) / 2
        
        for _ in 0..<50 {
            let randomCol = Int.random(in: 0..<columns)
            let randomRow = Int.random(in: 0..<rows)
            
            // 💡 3. x の位置に計算した sideMargin を使う
            let x = CGFloat(randomCol) * gridSize + sideMargin + (gridSize / 2) // 中心点に合わせるなら + gridSize/2
            let y = CGFloat(randomRow) * gridSize + 250
            
            let isOverlapping = questions.contains { bud in
                let dx = bud.positionX - Double(x)
                let dy = bud.positionY - Double(y)
                let dist = sqrt(dx*dx + dy*dy)
                return dist < gridSize
            }
            
            if !isOverlapping {
                return CGPoint(x: x, y: y)
            }
        }
        
        // フォールバック（ここも計算に合わせる）
        return CGPoint(x: CGFloat.random(in: sideMargin...(screenWidth - sideMargin)), y: CGFloat.random(in: 250...650))
    }
    
    
//     private func findEmptySpace() -> CGPoint {
//        let gridSize: CGFloat = 120 // お花のサイズより少し大きめに設定
//        let columns = Int((UIScreen.main.bounds.width - 200) / gridSize)
//        let rows = Int((500) / gridSize) // 庭の縦幅に合わせて調整
//        
//        // 最大50回、ランダムなマスを試行する
//        for _ in 0..<50 {
//            let randomCol = Int.random(in: 0..<columns)
//            let randomRow = Int.random(in: 0..<rows)
//            
//            let x = CGFloat(randomCol) * gridSize + 100
//            let y = CGFloat(randomRow) * gridSize + 250
//            
//            // 既存の芽と近すぎないかチェック
//            let isOverlapping = questions.contains { bud in
//                let dist = sqrt(pow(bud.positionX - Double(x), 2) + pow(bud.positionY - Double(y), 2))
//                return dist < gridSize // 距離がgridSize未満なら重なっているとみなす
//            }
//            
//            if !isOverlapping {
//                return CGPoint(x: x, y: y)
//            }
//        }
//        
//        // 万が一空きが見つからなかった時のフォールバック
//        return CGPoint(x: CGFloat.random(in: 100...700), y: CGFloat.random(in: 250...650))
//    }

    
    func answerQuestion(budID: UUID, answerText: String) {
        if let index = questions.firstIndex(where: { $0.id == budID }) {
            questions[index].answer = answerText
            questions[index].isAnswered = true
        }
    }
    
    func setRandomPrompt() {
        // 💡 inputText ではなく currentHint を更新するように変更
        currentHint = dailyPrompts.randomElement() ?? ""
    }
    
    
    // --- データの読み込み ---
    private func loadData() {
        // 💡 guard を使って、データが存在しない場合に備える
        if let data = UserDefaults.standard.data(forKey: QUESTIONS_KEY) {
            if let decoded = try? JSONDecoder().decode([QuestionBud].self, from: data) {
                self.questions = decoded
            }
        }
        
        if let settings = UserDefaults.standard.dictionary(forKey: USER_SETTINGS_KEY) {
            self.isSetupCompleted = settings["isSetup"] as? Bool ?? false
            
            // 💡 ここも安全に ID を復元するように修正
            if let nameA = settings["nameA"] as? String,
               let idAString = settings["idA"] as? String,
                let idA = UUID(uuidString: idAString) {
                self.userA = UserProfile(id: idA, name: nameA, icon: "person.fill")
            }
            
            if let nameB = settings["nameB"] as? String,
               let idBString = settings["idB"] as? String,
                let idB = UUID(uuidString: idBString) {
                self.userB = UserProfile(id: idB, name: nameB, icon: "person.wave.2.fill")
            }
        }
    }
    
    // --- データの保存 ---
    private func saveQuestions() {
        if let encoded = try? JSONEncoder().encode(questions) {
            UserDefaults.standard.set(encoded, forKey: QUESTIONS_KEY)
        }
    }
    
    private func saveSettings() {
        let settings: [String: Any] = [
            "isSetup": isSetupCompleted,
            "nameA": userA.name,
            "idA": userA.id.uuidString, // 💡 IDを保存
            "nameB": userB.name,
            "idB": userB.id.uuidString  // 💡 IDを保存
        ]
        UserDefaults.standard.set(settings, forKey: USER_SETTINGS_KEY)
    }
    
    func goToLogin() {
        appState = .login
    }
    
    func logout() {
        withAnimation(.easeInOut) {
            self.currentUser = nil
            // ログイン画面に戻す。もしホームに戻したいなら .home に変更
            self.appState = .login
        }
    }
    
    func selectUser(user: UserProfile) {
        withAnimation {
            self.currentUser = user
            self.appState = .garden // 💡 ここで画面を切り替える！
        }
    }
    
    // 💡 回答済み（咲いた花）だけを抽出し、フィルターをかける計算プロパティ
    var filteredHistory: [QuestionBud] {
        let answered = questions.filter { $0.isAnswered }
        if let filter = selectedAlbumFilter {
            return answered.filter { $0.mood == filter }
        }
        return answered
    }
    
    func goToAlbum() {
        appState = .album
    }
    
    
    // GardenViewModel.swift 内に追加
    func isBudAddressToMe(_ bud: QuestionBud) -> Bool {
        guard let current = currentUser else { return false }
        
        // 💡 名前ではなく、芽に刻まれた「宛先ID」が「自分のID」と同じかをチェック
        return bud.receiverID == current.id && !bud.isAnswered
    }
    
    
    
    // セットアップ完了時（SetupViewから呼ばれる想定）にフラグを立てる
    func completeSetup() {
        isSetupCompleted = true
        isShowingTutorial = true // 💡 庭に入った時にチュートリアルを出す
        appState = .login
    }
    
    
}








