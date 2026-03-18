//
//  GardenComponents.swift
//  KizunaTree
//
//  Created by すさきひとむ on 2026/02/26.
//

import SwiftUI


// --- セットアップ画面 ---
//struct SetupView: View {
//    @ObservedObject var viewModel: GardenViewModel
//    var body: some View {
//        VStack(spacing: 30) {
//            Text("ふたりの名前を教えてください").font(.title2).bold()
//            VStack(spacing: 20) {
//                TextField("一人目の名前", text: $viewModel.userA.name).textFieldStyle(.roundedBorder)
//                TextField("二人目の名前", text: $viewModel.userB.name).textFieldStyle(.roundedBorder)
//            }.padding(.horizontal)
//            Button("はじめる") {
//                if !viewModel.userA.name.isEmpty && !viewModel.userB.name.isEmpty {
//                    viewModel.isSetupCompleted = true
//                    withAnimation {
//                        viewModel.appState = .login // 💡 セットアップが終わったら一旦ホームへ
//                    }
//                }
//            }
//            .padding().background(.green).foregroundColor(.white).cornerRadius(15)
//        }
//        .padding().background(.white.opacity(0.8)).cornerRadius(20).padding()
//    }
//}
//

struct SetupView: View {
    @ObservedObject var viewModel: GardenViewModel
    @State private var animateEntry = false
    
    var body: some View {
        ZStack {
            BackgroundView()
            
            VStack(spacing: 30) {
                Spacer()
                
                Image(systemName: "sparkles")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                    .rotationEffect(.degrees(animateEntry ? 360 : 0))
                    .font(.largeTitle)
                
                Text("Register Your Names")
                    .font(.system(.title, design: .rounded)).bold()
                    .font(.largeTitle)
                
                VStack(spacing: 25) {
                    setupField(title: "Your Name", text: $viewModel.userA.name, icon: "person.fill")
                    setupField(title: "Partner's Name ", text: $viewModel.userB.name, icon: "person.2.fill")
                }
                .font(.largeTitle)
                .padding(.horizontal, 30)
                
                Spacer()
                
                Button(action: {
                    if !viewModel.userA.name.isEmpty && !viewModel.userB.name.isEmpty {
                        // 💡 1. ここで初めてIDを発行する（名前が同じでもIDは必ず別物になる）
                        viewModel.userA = UserProfile(id: UUID(), name: viewModel.userA.name)
                        viewModel.userB = UserProfile(id: UUID(), name: viewModel.userB.name)
                        
                        viewModel.isSetupCompleted = true
                        withAnimation(.spring()) {
                            viewModel.completeSetup()
                        }
                    }
                }) {
                    Text("Begin Journey")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 240, height: 60)
                        .background(
                            Capsule()
                                .fill(viewModel.userA.name.isEmpty || viewModel.userB.name.isEmpty ? Color.gray : Color.green)
                        )
                }
                .disabled(viewModel.userA.name.isEmpty || viewModel.userB.name.isEmpty)
                
                Text("You can change these names later in settings.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    
                Spacer()
            }
            .opacity(animateEntry ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { animateEntry = true }
        }
    }
    
    func setupField(title: String, text: Binding<String>, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.caption).bold().foregroundColor(.gray)
            HStack {
                Image(systemName: icon).foregroundColor(.green)
                TextField("Enter name", text: text)
            }
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(15)
        }
    }
}
// --- ログイン選択画面 ---
//struct LoginView: View {
//    @ObservedObject var viewModel: GardenViewModel
//    var body: some View {
//        VStack(spacing: 40) {
//            Text("いま使うのはどっち？").font(.largeTitle).bold()
//            HStack(spacing: 50) {
//                userButton(user: viewModel.userA)
//                userButton(user: viewModel.userB)
//            }
//        }
//    }
//    func userButton(user: UserProfile) -> some View {
//        Button(action: { withAnimation { viewModel.selectUser(user: user) } }) {
//            VStack {
//                Image(systemName: user.icon).font(.system(size: 50))
//                Text(user.name).font(.headline)
//            }
//            .frame(width: 160, height: 160).background(.white).cornerRadius(25).shadow(radius: 5)
//        }
//    }
//}

struct LoginView: View {
    @ObservedObject var viewModel: GardenViewModel
    
    var body: some View {
        VStack(spacing: 50) {
            VStack(spacing: 10) {
                Text("Welcome Back")
                    .font(.system(.largeTitle, design: .rounded)).bold()
                Text("Who is visiting the garden today?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 40) {
                userButton(user: viewModel.userA)
                userButton(user: viewModel.userB)
            }
        }
    }
    
    func userButton(user: UserProfile) -> some View {
        Button(action: { withAnimation { viewModel.selectUser(user: user) } }) {
            VStack(spacing: 15) {
                Image(systemName: user.icon)
                    .font(.system(size: 50))
                    .foregroundColor(.green)
                Text(user.name)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            .frame(width: 150, height: 150)
            .background(Color.white.opacity(0.9))
            .cornerRadius(25)
            .shadow(color: .black.opacity(0.05), radius: 10)
        }
    }
}

//// --- メインのお花畑 ---
//struct MainGardenView: View {
//    @ObservedObject var viewModel: GardenViewModel
//    @Binding var showingAnswerInput: QuestionBud?
//    @State private var showPromptCard: Bool = false
//    
//   
//    var body: some View {
//        ZStack {
//            ForEach(viewModel.questions) { bud in
//                BudOrFlowerView(bud: bud) {
//                    if bud.senderName != viewModel.currentUser?.name && !bud.isAnswered {
//                        showingAnswerInput = bud
//                    }
//                }
//                .position(x: bud.positionX, y: bud.positionY)
//            }
//            VStack {
//                HStack {
//                    
//                    Button(action: {
//                        viewModel.logout()
//                    }){ Text("交代")}
//                    
//                    .padding(10).background(.white.opacity(0.8)).cornerRadius(12)
//                    Spacer()
//                    Button(action: viewModel.setRandomPrompt) {
//                        Label("ヒント", systemImage: "lightbulb.fill").padding(10).background(.yellow).cornerRadius(12)
//                    }.foregroundColor(.black)
//                    
//                    Button(action: { viewModel.goToAlbum() }) {
//                        Image(systemName: "photo.on.rectangle.angled")
//                            .padding(10).background(.white.opacity(0.8)).cornerRadius(12)
//                    }
//                }.padding()
//                
//                // 💡 問いかけカードの表示
//                if showPromptCard {
//                    promptCard
//                        .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
//                }
//                
//                
//                Spacer()
//                inputArea
//            }
//        }
//    }
//    var inputArea: some View {
//        VStack(spacing: 15) {
//            Picker("気分", selection: $viewModel.selectedMood) {
//                ForEach(Mood.allCases) { mood in Text(mood.rawValue).tag(mood) }
//            }.pickerStyle(.segmented).padding(.horizontal)
//            HStack {
//                TextField("メッセージ...", text: $viewModel.inputText).padding().background(.white).cornerRadius(15)
//                Button(action: viewModel.plantBud) {
//                    Image(systemName: "plus.circle.fill").font(.largeTitle).foregroundColor(viewModel.selectedMood.color)
//                }.disabled(viewModel.inputText.isEmpty)
//            }.padding([.horizontal, .bottom])
//        }.background(.white.opacity(0.6))
//    }
//    
//    private var promptCard: some View {
//        Text(viewModel.inputText)
//            .font(.system(.body, design: .rounded))
//            .padding()
//            .background(.white)
//            .cornerRadius(15)
//            .shadow(radius: 10)
//            .padding(.horizontal)
//            .onTapGesture { withAnimation { showPromptCard = false } }
//    }
//}

struct MainGardenView: View {
    
    
    
    @ObservedObject var viewModel: GardenViewModel
    @Binding var showingAnswerInput: QuestionBud?
    
    //privateでした
    @State  var showPromptCard = false // 💡 ヒント表示用のアニメーション状態
    
    // 💡 1. 選択されたお花を保持する状態を追加
    //privateでした
    @Binding  var selectedFlower: QuestionBud?
    
    // ... 他の変数 ...
    @State private var celebrationScale: CGFloat = 0.8 // 💡 アニメーション用の状態を追加

    // 💡 チュートリアルのステップ管理用
    @State private var tutorialStep = 0
    
    
    var body: some View {
        ZStack {
            
            
            VStack {
                Spacer(minLength: 10)
                   
                Image("Renga_Wall") // イラレの名前と合わせる
                    .resizable()
                    .scaledToFill()
                    .frame(height: UIScreen.main.bounds.height * 0.6) // 画面の約6割
                Spacer()
            }
            .ignoresSafeArea()
            
            // --- お花畑の描画層 ---
            ForEach(viewModel.questions) { bud in
                BudOrFlowerView(bud: bud, action: {
                    if bud.isAnswered {
                        // 💡 咲いている花なら、詳細をセットして表示
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            selectedFlower = bud
                        }
                        // 💡 タップされた時の処理
                    }
                    // 💡 タップされた時の処理
                    else if viewModel.isBudAddressToMe(bud) {
                        // 💡 修正ポイント：名前の比較をやめて、「自分宛ての芽か」を判定する
                            showingAnswerInput = bud
                        
                    }
                }, viewModel: viewModel)
                .position(x: bud.positionX, y: bud.positionY)
                .zIndex(1) // 💡 1以上の数字を入れて、背景より手前に配置
            }
            
            // --- UI操作層 ---
            VStack {
                headerArea
                
                if showPromptCard {
                    promptCard
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .opacity
                        ))
                }
                
                if viewModel.hasPendingMessagesForMe {
                    Text("A new bud arrived from \(viewModel.currentUser?.name ?? "")! 🌸")
                        .font(.system(.subheadline, design: .rounded))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .padding(.top, 10)
                    
//                        .font(.footnote) // 💡 小さめの注釈サイズ
//                        .padding(.vertical, 8).padding(.horizontal, 16)
//                        .background(.ultraThinMaterial)
//                        .clipShape(Capsule())
                }
                Spacer()
                inputArea
                  
            }
            .zIndex(5)
            // 💡 2. 詳細オーバーレイ層（最前面）
            if let flower = selectedFlower {
                FlowerDetailOverlay(bud: flower) {
                    withAnimation(.easeIn(duration: 0.2)) {
                        selectedFlower = nil
                    }
                }
                .zIndex(10) // 確実に一番上に表示
            }
            
            
            
           

            
            
            
            
        }
        
        // MainGardenView.swift の body (ZStackの最後)
        
        if viewModel.showFullGardenCelebration {
            ZStack {
                // 背景を少し暗くして集中させる
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture { viewModel.showFullGardenCelebration = false }
                
                // お祝いカード
                VStack(spacing: 25) {
                    Text("Wonderful!")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                    
                    // 💡 symbolEffect の代わりに自作アニメーション
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)
                        .scaleEffect(celebrationScale) // 💡 大きさを変える
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                                    celebrationScale = 1.2
                                }
                            }
                        }
                    
                    VStack(spacing: 12) {
                        Text("Your garden is now full of\n24 beautiful thoughts!")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                        
                        Text("Every bud has its own story.\nLet’s look back at your journey in the Album.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal)
                    
                    Button(action: {
                        withAnimation {
                            viewModel.showFullGardenCelebration = false
                        }
                    }) {
                        Text("Got it!")
                            .font(.headline).bold()
                            .foregroundColor(.white)
                            .frame(width: 160, height: 50)
                            .background(Color.green)
                            .cornerRadius(25)
                            .shadow(radius: 5)
                    }
                }
                .padding(30)
                .background(Color.white)
                .cornerRadius(30)
                .shadow(radius: 20)
                .padding(40)
                .transition(.scale.combined(with: .opacity)) // 💡 フワッと出てくる
            }
            
        }
        
        // --- 💡 3. デモンストレーション（チュートリアル）層 ---
        if viewModel.isShowingTutorial {
            tutorialOverlay // 下で定義
                .zIndex(30)
        }
        
    }
    
    // 💡 チュートリアル用の画面
    // MainGardenView.swift 内の tutorialOverlay
    
    private var tutorialOverlay: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        if tutorialStep < 2 { tutorialStep += 1 }
                        else { viewModel.isShowingTutorial = false; tutorialStep = 0 }
                    }
                }
            
            // --- ここから位置調整エリア ---
            VStack {
                if tutorialStep == 0 {
                    // 【下部に配置】想いを植える説明
                    Spacer() // 💡 これで一番下に押し下げる
                    explanationBubble(text: "Choose your mood and leave a message to plant your thought.", arrow: .bottom)
                        .padding(.bottom, 160) // 💡 下端からの距離（入力欄の高さに合わせて調整）
                    
                } else if tutorialStep == 1 {
                    // 【中央に配置】返信・開花の説明
                    Spacer()
                    explanationBubble(text: "When a message arrives, reply to it to make a beautiful flower bloom!", arrow: .top)
                    Spacer() // 💡 上下をSpacerで挟むと画面のド真ん中に来ます
                    
                } else if tutorialStep == 2 {
                    // 【上部に配置】24個の制限の説明
                    explanationBubble(text: "Your garden can hold up to 24 thoughts.\nLet's fill it with your bond!", arrow: .top)
                        .padding(.top, 100) // 💡 上端（ノッチ付近）からの距離
                    Spacer() // 💡 これで一番上に押し上げる
                }
            }
            .transition(.opacity) // 切り替え時のエフェクト
        }
    }
    // 💡 吹き出しのパーツ
    func explanationBubble(text: String, arrow: Edge) -> some View {
        VStack {
            Text(text)
                .font(.system(.body, design: .rounded)).bold()
                .padding()
                .background(Color.white)
                .cornerRadius(15)
                .foregroundColor(.black)
                .shadow(radius: 10)
                .padding(40)
        }
    }
  
    
    // --- Header Area ---
    private var headerArea: some View {
        HStack(spacing: 15) {
            Button(action: { viewModel.logout() }) {
                HStack {
                    Image(systemName: "arrow.left.arrow.right")
                    Text("Switch User").font(.subheadline).bold() // 💡 headlineより控えめに
                }
                .padding(10)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
            }
            
            Spacer()
            
            // Hint Button
            Button(action: {
                withAnimation(.spring()) {
                    viewModel.setRandomPrompt()
                    showPromptCard = true
                }
            }) {
                Label("HINT", systemImage: "lightbulb.fill")
                    .font(.caption).bold()
                    .padding(10)
                    .background(Color.yellow)
                    .cornerRadius(12)
            }
            
            // Album Button
            Button(action: { viewModel.goToAlbum() }) {
                HStack(spacing:8) { Image(systemName: "photo.on.rectangle.angled")
                    Text("ALBUM")
                }
                    .font(.caption).bold()
                    .padding(10)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
    
    // --- ヒントカード ---
    private var promptCard: some View {
        Text(viewModel.currentHint)
            .font(.system(.body, design: .rounded))
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(15)
            .shadow(color: .black.opacity(0.1), radius: 10)
            .padding(.horizontal)
            .onTapGesture {
                withAnimation { showPromptCard = false }
            }
    }
    
    // --- 下部入力エリア（ムード選択 ＋ テキスト入力） ---
    private var inputArea: some View {
        
        
        VStack(spacing: 20) {
            
//            // 💡 満タンの時だけ出る「合図（警告）」
//            if viewModel.isGardenFull {
//                HStack {
//                    Image(systemName: "exclamationmark.triangle.fill")
//                    Text("Garden is full. Let's bloom some flowers first!")
//                }
//                .font(.caption).bold()
//                .foregroundColor(.orange)
//                .padding(.vertical, 8)
//                .frame(maxWidth: .infinity)
//                .background(Color.orange.opacity(0.1))
//                .cornerRadius(10)
//                .padding(.horizontal)
//                .transition(.move(edge: .bottom).combined(with: .opacity))
//            }
            
            // カスタムムードボタン
            HStack(spacing: 20) {
                ForEach(Mood.allCases) { mood in
                    Button(action: {
                        viewModel.selectedMood = mood
                        UISelectionFeedbackGenerator().selectionChanged()
                    }) {
                        VStack {
                            Circle()
                                .fill(mood.color)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: viewModel.selectedMood == mood ? 3 : 0)
                                )
                                .shadow(radius: viewModel.selectedMood == mood ? 4 : 0)
                            Text(mood.displayName)
                                .font(.caption2).bold()
                                .foregroundColor(viewModel.selectedMood == mood ? .primary : .gray)
                        }
                    }
                    .scaleEffect(viewModel.selectedMood == mood ? 1.2 : 1.0)
                    .animation(.spring(), value: viewModel.selectedMood)
                }
            }
            
            // メッセージ入力
            HStack {
                TextField("Message...", text: $viewModel.inputText)
                    .padding()
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(15)
                // 💡 満タンなら入力自体も薄くして「打てない感」を出す
                    .opacity(viewModel.isGardenFull ? 0.5 : 1.0)
                    .disabled(viewModel.isGardenFull)
                
                
                Button(action: {
                    viewModel.plantBud()
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(viewModel.isGardenFull ? .gray : viewModel.selectedMood.color)
                }
                // 💡 ここがポイント：満タン or 未入力ならボタンを無効化
                .disabled(viewModel.isGardenFull || viewModel.inputText.isEmpty)
            }
            .padding([.horizontal, .bottom])
        }
        .padding(.top)
        .background(.ultraThinMaterial)
    }
}

// --- 芽と花 ---


struct BudOrFlowerView: View {
    let bud: QuestionBud
    let action: () -> Void
    @ObservedObject var viewModel: GardenViewModel
    
    // アニメーション用状態
    @State private var flowerScale: CGFloat = 0.5
    @State private var petalOpacity: Double = 0.0
    @State private var isPulsing: Bool = false
    @State private var isSwaying: Bool = false
    
    
//    // 💡 これを追加することで「private保護レベル」を突破します
//    init(bud: QuestionBud, action: @escaping () -> Void, viewModel: GardenViewModel) {
//        self.bud = bud
//        self.action = action
//        self.viewModel = viewModel
//    }
    
    
    //タップしたら下にメッセでるか判定
    @State private var isDetailShown :Bool = false
    
    // 自分宛ての未回答の芽かどうかを判定
    var isTargetMe: Bool {
        // 名前ではなく、ログインしている自分のIDと、芽に設定された送り先IDを比べる
        guard let currentID = viewModel.currentUser?.id else { return false }
        return bud.receiverID == currentID && !bud.isAnswered
    }
    
    
    
    var body: some View {
        VStack(spacing: 0) {
            if bud.isAnswered {
                // --- 咲いたお花セクション ---
                flowerSection
                
                
                // 💡 タップされた時だけ表示されるメッセージ
//                if isDetailShown {
//                    Text(bud.answer)
//                        .font(.system(.caption, design: .rounded)).bold()
//                        .padding(.horizontal, 12)
//                        .padding(.vertical, 8)
//                        .background(.ultraThinMaterial)
//                        .clipShape(Capsule())
//                        .shadow(radius: 3)
//                        .transition(.asymmetric(
//                            insertion: .scale.combined(with: .opacity),
//                            removal: .opacity
//                        ))
//                    // 茎の真下に配置するための微調整
//                        .offset(y: -10)
//                }
                
            } else {
                // --- 芽のセクション（ズレ修正版） ---
                VStack(spacing: 0) {
                    // 💡 ポイント1: ZStack(alignment: .center) で基準点を中央に統一
                    ZStack(alignment: .center) {
                        
                        // 1. 背後の光（自分宛てのみ、最背面に配置）
                        if isTargetMe {
                            Circle()
                                .fill(bud.mood.color.opacity(0.3))
                                .frame(width: 50, height: 50)
                                .offset(y: 10)
                                .scaleEffect(isPulsing ? 1.4 : 1.0)
                                .opacity(isPulsing ? 0 : 1)
                        }
                        
                        // 2. 芽の本体（これがZStackの真ん中に位置する）
                        Image("MyBud")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80) // 💡 ちょうどいい大きさに調整
                            .shadow(color: isTargetMe ? bud.mood.color : .clear, radius: 5)
                        // 💡 anchor: .bottom にすることで、描いたイラストの「下端」を軸に揺れます
                            .rotationEffect(.degrees(isTargetMe && isSwaying ? 10 : 0), anchor: .bottom)
                      
                        
                        // 3. バッジ（前面の右上に配置）
                        if isTargetMe {
                            Text("from\n\(bud.senderName)")
                                .font(.system(size: 8, weight: .bold, design: .rounded))
                                .multilineTextAlignment(.center) // 💡 2行を中央に揃える
                                .lineSpacing(-2)                 // 💡 行間が広すぎる場合はマイナスで詰められます
                                .padding(.horizontal, 6)
                                .padding(.vertical, 4)
                                .background(bud.mood.color.opacity(0.9))
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                            // 💡 ポイント3: バッジだけを芽の中心から右上に飛ばす
                                .offset(x: 28, y: -22)
                        }
                    }
                    // 💡 ポイント2: コンテンツ（光の輪など）に関わらずサイズを固定
                    // これにより下の「茎」との接続点が常に中央に保たれます
                    .frame(width: 60, height: 60)
                    // 自分宛てなら全体を少し上下にふわふわ浮かせる
                    .offset(y: (isTargetMe && isPulsing) ? -5 : 0)
                    
                    // 4. 茎（ZStackの真下に繋がる）
                }
                .onAppear {
                    if isTargetMe {
                        // 波動アニメーションの開始
                        withAnimation(.easeOut(duration: 2.0).repeatForever(autoreverses: false)) {
                            isPulsing = true
                        }
                        // ゆらゆらアニメーションの開始
                        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                            isSwaying = true
                        }
                    }
                }
            }
        }
        // 💡 ここが修正ポイント！
        .frame(width: 120, height: 120) // タップしやすいように少し広げる
        .contentShape(Rectangle())      // 透明な部分もタップに反応させる
        .onTapGesture {
            print("Tap detected on bud from: \(bud.senderName)") // 確認用
            action()
          
        }
    }
    
    // --- お花の表示ロジック（子Viewとして分離） ---
    private var flowerSection: some View {
        VStack(spacing: 0) {
            ZStack {
                
                Image("Flower_\(bud.mood.rawValue)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height:100 ) // イラストに合わせてサイズ調整
                    .scaleEffect(flowerScale)
                    .opacity(petalOpacity)
                
//                Text(bud.answer)
//                    .font(.system(.caption2, design: .rounded)).bold()
//                    .padding(.horizontal, 10)
//                    .padding(.vertical, 6)
//                    .background(.ultraThinMaterial)
//                    .clipShape(Capsule())
//                    .offset(y: 60) // お花の上に浮かせる
//                    .frame(maxWidth: 150) // 文字が広がりすぎないように制限
//                    .multilineTextAlignment(.center) // 2行になっても真ん中寄せ
                Text({
                    let words = bud.answer.components(separatedBy: " ")
                    if words.count > 3 {
                        return words.prefix(3).joined(separator: " ") + "..."
                    } else {
                        return bud.answer
                    }
                }())
                .font(.system(.caption2, design: .rounded)).bold()
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .offset(y: 60)
                .frame(maxWidth: 150)
                .multilineTextAlignment(.center)
            }
            
        
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) {
                flowerScale = 1.0
                petalOpacity = 1.0
            }
        }
    }
    
    // 花の形を作る関数
//    func flowerShape(color: Color) -> some View {
//        ZStack {
//            ForEach(0..<5) { i in
//                Circle().fill(color.opacity(0.6)).frame(width: 35, height: 35)
//                    .offset(x: 18).rotationEffect(.degrees(Double(i) * 72))
//            }
//            Circle().fill(.yellow).frame(width: 15, height: 15)
//        }
//    }
}
// --- 回答用シート ---
struct AnswerSheetView: View {
    let bud: QuestionBud
    
    @Binding var showingAnswerInput: QuestionBud?
    //@Binding var showingQuestionInput: QuestionBud?
    @Binding var answerText: String
    @ObservedObject var viewModel: GardenViewModel
    var onComplete: () -> Void
    var body: some View {
        VStack(spacing: 25) {
            Text("Message from \(bud.senderName)")
                .font(.headline)
            
            
            
            Text(bud.text)
                .font(.system(.title3, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundColor(bud.mood.color)
            
            Divider()
            
//            TextField("お返事を書く...", text: $answerText)
//                .textFieldStyle(.roundedBorder)
//                .padding()
            VStack(alignment: .leading, spacing: 10) {
                Text("Your Reply").font(.caption).bold().foregroundColor(.gray)
                
                // 💡 axis: .vertical を追加することで、長くなると自動で改行されます
                TextField("Write your heart here...", text: $answerText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6) // 最小3行、最大6行まで自動で伸びる設定（お好みで）
            }
            .padding()
            
            Button {
                
                SoundManager.instance.playSound(sound: "bloom")
                // 💡 決定的な瞬間の演出
                withAnimation(.easeInOut(duration: 0.8)) {
                    viewModel.answerQuestion(budID: bud.id, answerText: answerText)
                }
                
                // 触覚フィードバック（強い振動）
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                
                answerText = ""
                showingAnswerInput = nil
            } label: {
                Text("Let it Bloom") // 💡 「咲かせよう」という粋な表現
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 55)
                    .background(bud.mood.color)
                    .cornerRadius(16)
            }
            .disabled(answerText.isEmpty)

            
//            Button("お花を咲かせる") {
//                // 💡 決定的な瞬間の演出
//                withAnimation(.easeInOut(duration: 0.8)) {
//                    viewModel.answerQuestion(budID: bud.id, answerText: answerText)
//                }
//                
//                // 触覚フィードバック（強い振動）
//                let generator = UINotificationFeedbackGenerator()
//                generator.notificationOccurred(.success)
//                
//                answerText = ""
//                showingAnswerInput = nil
//            }
        }
        .padding()
    }
}
    

struct BackgroundView: View {
    var body: some View {
                ZStack {
                    // 1. Sky (最背面: これはSwiftUIのグラデーションがおすすめ)
                    LinearGradient(
                        gradient: Gradient(colors: [Color(hex: "87CEEB"), Color(hex: "E0F7FA")]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                    
                    Spacer()
                    // 2. Brick Wall (レンガの壁)
//                    VStack {
//                        Image("Renga_Wall") // イラレの名前と合わせてください
//                            .resizable()
//                            .scaledToFill()
//                            .frame(height: UIScreen.main.bounds.height * 0.6) // 画面の約6割
//                        Spacer()
//                    }
//                    .ignoresSafeArea()
                    
                    // 3. Ground (土の地面)
                    
                }
//        ZStack {
//            // 1. Sky
//            LinearGradient(
//                gradient: Gradient(colors: [Color(hex: "87CEEB"), Color(hex: "E0F7FA")]),
//                startPoint: .top,
//                endPoint: .center
//            )
//            .ignoresSafeArea()
//            
//            GeometryReader { geometry in
//                let w = geometry.size.width
//                let h = geometry.size.height
//                let wallY = h * 0.25
//                let wallHeight = h * 0.55
//                
//                // 2. Brick Wall
//                Path { path in
//                    path.addRect(CGRect(x: 0, y: wallY, width: w, height: wallHeight))
//                }
//                .fill(
//                    LinearGradient(
//                        gradient: Gradient(colors: [Color(hex: "A0522D"), Color(hex: "8B4513")]),
//                        startPoint: .top,
//                        endPoint: .bottom
//                    )
//                )
//                
//                // Bricks Pattern (目地)
//                Group {
//                    // 横線
//                    let rowCount = Int(wallHeight / 15)
//                    ForEach(0..<rowCount, id: \.self) { i in
//                        Path { path in
//                            let y = wallY + CGFloat(i) * 15
//                            path.move(to: CGPoint(x: 0, y: y))
//                            path.addLine(to: CGPoint(x: w, y: y))
//                        }
//                        .stroke(Color(hex: "D2B48C").opacity(0.4), lineWidth: 1)
//                    }
//                }
//                
//                // 3. Ground (石畳)
//                VStack {
//                    Spacer()
//                    Path { path in
//                        path.move(to: CGPoint(x: 0, y: 0))
//                        path.addQuadCurve(
//                            to: CGPoint(x: w, y: 0),
//                            control: CGPoint(x: w * 0.5, y: -20)
//                        )
//                        path.addLine(to: CGPoint(x: w, y: h * 0.45))
//                        path.addLine(to: CGPoint(x: 0, y: h * 0.45))
//                        path.closeSubpath()
//                    }
//                    .fill(
//                        LinearGradient(
//                            gradient: Gradient(colors: [Color(hex: "A9A9A9"), Color(hex: "D3D3D3")]),
//                            startPoint: .top,
//                            endPoint: .bottom
//                        )
//                    )
//                    .frame(height: h * 0.45)
//                }
//            }
//            .ignoresSafeArea(edges: .bottom)
//        }
    }
}
// 💡 16進数で色を指定しやすくする拡張（もし別ファイルに入れていなければ、ここに入れておいてください）
// extension Color { ... (前のコードと同じ) }

// 💡 16進数で色を指定しやすくする拡張（便利なので入れておいてください）
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: GardenViewModel
    
    var body: some View {
        VStack(spacing: 30) { // 全体のバランスを考えて間隔を調整
            Spacer()
            
            // アプリのロゴ的なアイコンセクション
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 220, height: 220)
                
                // 💡 仁歩さんの描いたイラストを表示
                Image("MyBud")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 160)
                    .offset(y: -28)
            }
            
            // タイトルとサブタイトル
            VStack(spacing: 12) {
                Text("Kizuna Garden")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("A flower for every thought")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.secondary)
                    .italic()
            }
            
            Spacer()
            
            // 💡 ボタンと「縦画面のお願い」セクション
            VStack(spacing: 24) {
                Button(action: {
                    withAnimation(.spring()) {
                        if viewModel.isSetupCompleted {
                            // セットアップ済みならログイン（ユーザー選択）へ
                            viewModel.appState = .login
                        } else {
                            // 未完了なら導入画面へ
                            viewModel.appState = .introduction
                        }
                    }
                }) {
                    Text("Enter the Garden")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 220, height: 60)
                        .background(Color.green)
                        .cornerRadius(30)
                        .shadow(radius: 5)
                }
                
                // 💡 縦向きのスマホアイコンと大きなテキストで強調
                VStack(spacing: 12) {
                    Image(systemName: "iphone.gen3") // 縦向きのスマホ
                        .font(.system(size: 40))
                        .foregroundColor(.green)
                    
                    Text("Please play in Portrait view")
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("Kizuna Garden is best experienced vertically.")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 10)
            }
            
            Spacer()
        }
       
    }
}
    
//    struct AlbumView: View {
//        @ObservedObject var viewModel: GardenViewModel
//        
//        var body: some View {
//            VStack(spacing: 0) {
//                // ヘッダー
//                HStack {
//                    Button("戻る") { viewModel.appState = .garden }
//                        .padding().background(.white.opacity(0.8)).cornerRadius(12)
//                    Spacer()
//                    Text("思い出アルバム").font(.headline)
//                    Spacer()
//                }.padding()
//                
//                // フィルターボタン
//                ScrollView(.horizontal, showsIndicators: false) {
//                    HStack {
//                        FilterButton(title: "全部", isSelected: viewModel.selectedAlbumFilter == nil) {
//                            viewModel.selectedAlbumFilter = nil
//                        }
//                        ForEach(Mood.allCases) { mood in
//                            FilterButton(title: mood.rawValue, isSelected: viewModel.selectedMood == mood, color: mood.color) {
//                                viewModel.selectedAlbumFilter = mood
//                            }
//                        }
//                    }.padding(.horizontal)
//                }
//                
//                Spacer()
//                
//                // 💡 横スクロールのお花たち
//                if viewModel.filteredHistory.isEmpty {
//                    Text("まだお花が咲いていないようです").foregroundColor(.gray)
//                    Spacer()
//                } else {
//                    ScrollView(.horizontal, showsIndicators: false) {
//                        HStack(spacing: 30) {
//                            ForEach(viewModel.filteredHistory) { bud in
//                                AlbumFlowerCard(bud: bud)
//                            }
//                        }
//                        .padding(.horizontal, 40)
//                    }
//                    Spacer()
//                }
//            }
//            .background(BackgroundView())
//        }
//    }
    
struct AlbumView: View {
    @ObservedObject var viewModel: GardenViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: { viewModel.appState = .garden }) {
                    Image(systemName: "chevron.left")
                    Text("Return to Garden")
                }
                .font(.headline)
                .padding().background(.ultraThinMaterial).cornerRadius(12)
                
                Spacer()
                Text("Kizuna Album").font(.title2).bold()
                Spacer()
                
                // ダミーで右側を空けるための Spacer
                Color.clear.frame(width: 70, height: 1)
            }
            .padding()
            
            // Mood Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterButton(title: "All", isSelected: viewModel.selectedAlbumFilter == nil) {
                        viewModel.selectedAlbumFilter = nil
                    }
                    ForEach(Mood.allCases) { mood in
                        // mood.rawValue は英語になっている前提（Happy, Sadなど）
                        FilterButton(title: mood.displayName, isSelected: viewModel.selectedAlbumFilter == mood, color: mood.color) {
                            viewModel.selectedAlbumFilter = mood
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 10)
            
            Spacer()
            
            if viewModel.filteredHistory.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "flower.tulip")
                        .font(.system(size: 60)).foregroundColor(.gray.opacity(0.5))
                    Text("No flowers have bloomed yet.\nLet's send a message!")
                        .font(.callout).multilineTextAlignment(.center).foregroundColor(.gray)
                }
                Spacer()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 30) {
                        ForEach(viewModel.filteredHistory) { bud in
                            AlbumFlowerCard(bud: bud)
                        }
                    }
                    .padding(.horizontal, 40)
                }
                Spacer()
            }
        }
        .background(BackgroundView())
    }
}





    // フィルター用のボタン部品
    struct FilterButton: View {
        let title: String
        let isSelected: Bool
        var color: Color = .gray
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                Text(title)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(isSelected ? color : Color.white.opacity(0.5))
                    .foregroundColor(isSelected ? .white : .black)
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(color, lineWidth: 1))
            }
        }
    }
    


// 💡 お花とメッセージのカード部品
struct AlbumFlowerCard: View {
    let bud: QuestionBud
    
    var body: some View {
        
        VStack(spacing: 0) {
            // 💡 お花の上におしゃれなフレーム（枠）を追加するイメージ
            ZStack {
                // 装飾用の円形グラデーション
                Circle()
                    .fill(bud.mood.color.opacity(0.1))
                    .frame(width: 250, height: 250)
                    .blur(radius: 20)
                
                Image("FlowerVase_\(bud.mood.rawValue)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 280, height: 280)
            }
            .padding(.top, 20)
            
            // メッセージ部分を「ポラロイド写真」風に
            // AlbumFlowerCard.swift (または AlbumView 内のカード部分)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("From: \(bud.senderName)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(bud.date, style: .date)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                // 💡 質問内容：layoutPriority(1) を追加して改行を優先させる
                Text(bud.text)
                    .font(.subheadline).bold()
                    .foregroundColor(.primary)
                    .lineLimit(nil) // 👈 行数制限を解除
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1) // 👈 描画の優先度を上げて、省略 (...) を防ぐ
                
                Divider()
                
                if !bud.answer.isEmpty {
                    Text("Reply:")
                        .font(.caption).bold()
                        .foregroundColor(bud.mood.color)
                    
                    // 💡 回答内容
                    Text(bud.answer)
                        .font(.body).italic()
                        .foregroundColor(.secondary)
                        .lineLimit(nil) // 👈 行数制限を解除
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)
                }
            }
            .frame(width: 240) // 👈 カード内のテキストエリアの「横幅」を固定して、強制的に改行させる
            .padding(20)
            // AlbumView.swift の背景部分
            .background(
                ZStack {
                    // 💡 温かみのあるベージュ系のグラデーション（木のテーブルのような安心感）
                    LinearGradient(
                        gradient: Gradient(colors: [Color(hex: "F5F5DC"), Color(hex: "EADDCA")]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                    
                    // 💡 背景に薄く「葉っぱ」の模様を散りばめる
                    ForEach(0..<5) { i in
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.green.opacity(0.05))
                            .offset(x: CGFloat.random(in: -150...150), y: CGFloat.random(in: -300...300))
                            .rotationEffect(.degrees(Double.random(in: 0...360)))
                    }
                }
            )
            .cornerRadius(2) // 💡 あえて少し角を立てて紙っぽさを出す
            .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
            .padding(10)
            .background(Color.white) // 外枠
            .shadow(radius: 2)
        }
        
        
      
    }
}
