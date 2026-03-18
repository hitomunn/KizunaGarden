//
//  KizunaGardenView.swift
//  KizunaTree
//
//  Created by すさきひとむ on 2026/02/26.
//

import SwiftUI


struct KizunaGardenView: View {
    @ObservedObject var viewModel: GardenViewModel
    @State private var showingAnswerInput: QuestionBud? = nil
    @State private var showingQuestionInput: QuestionBud? = nil
    @State private var answerText: String = ""
    // 💡 画面の向きを検知するための変数
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @State private var selectedFlower: QuestionBud? = nil
    
    
    var body: some View {
        ZStack {
            BackgroundView()
            
            switch viewModel.appState {
            case .home:
                HomeView(viewModel: viewModel)
                
            case .introduction :
                IntroductionView(viewModel: viewModel)
                
            case .setup:
                SetupView(viewModel: viewModel)
            case .login:
                LoginView(viewModel: viewModel)
            case .garden:
                // 💡 ここで $showingAnswerInput を確実に渡す
                MainGardenView(viewModel: viewModel, showingAnswerInput: $showingAnswerInput,selectedFlower: $selectedFlower)
                
            case .album: AlbumView(viewModel: viewModel)
            }
            // 💡 3. 詳細オーバーレイ（最前面に表示）
            if let flower = selectedFlower {
                FlowerDetailOverlay(bud: flower) {
                    withAnimation(.spring()) {
                        selectedFlower = nil // 閉じるとき
                    }
                }
                .zIndex(10) // 確実に他のUIより上に
            }
        }
        // KizunaGardenView.swift 内
        .sheet(item: $showingAnswerInput) { bud in
            AnswerSheetView(
                bud: bud,
                showingAnswerInput: $showingAnswerInput,
                answerText: $answerText,
                viewModel: viewModel
            ) {
                // 💡 onComplete: お花が咲いた後の処理（空でも動きます）
                print("\(bud.senderName)さんへの回答が完了しました！")
            }
            // iPadなどで見た時にシートを半分で止める設定
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        // 💡 ここを追加：横向きになった時だけ「戻してね」画面を出す
      
//            .overlay {
//                // 💡 デバイスの向きを直接取得して判定
//                if UIDevice.current.orientation.isLandscape {
//                    ZStack {
//                        Color.white.ignoresSafeArea()
//                        
//                        VStack(spacing: 25) {
//                            Image(systemName: "iphone.gen3.badge.play")
//                                .font(.system(size: 80))
//                                .rotationEffect(.degrees(-90))
//                                .foregroundColor(.green)
//                            
//                            VStack(spacing: 10) {
//                                Text("Please rotate your device")
//                                    .font(.system(.title2, design: .rounded)).bold()
//                                
//                                Text("Kizuna Garden is best experienced in vertical view.")
//                                    .font(.subheadline)
//                                    .foregroundColor(.secondary)
//                            }
//                        }
//                        .frame(maxWidth: .infinity, maxHeight: .infinity)
//                    }
//                }
//            }
//        .animation(.default, value: verticalSizeClass)
    }
}

