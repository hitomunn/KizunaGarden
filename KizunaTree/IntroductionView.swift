//
//  File.swift
//  KizunaGarden
//
//  Created by すさきひとむ on 2026/02/28.
//

import SwiftUI

// 光の粒（パーティクル）のデータ構造
struct LightParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: Double
}

struct IntroductionView: View {
    @ObservedObject var viewModel: GardenViewModel
    @State private var step = 0 // 現在のステップ (0, 1, 2)
    @State private var textOpacity = 0.0
    @State private var cloudOffset: CGFloat = 0.0
    @State private var particles: [LightParticle] = []
    
    // ストーリーのテキスト設定
    let stories = [
        ("hourglass", "Connected in Spirit", "Even when your schedules don't match and you're apart..."),
        ("leaf.fill", "Plant a Thought", "You can always plant a small 'thought' in this digital garden."),
        ("flower.tulip.fill", "Watch it Bloom", "Your thought today becomes a beautiful reply tomorrow. Let's grow your bond.")
    ]
    
    var body: some View {
        ZStack {
            // --- 🏞️ 背景レイヤー ---
            BackgroundView() // 共通の空色グラデーション
            
            // ☁️ 動く雲
            ZStack {
                Image(systemName: "cloud.fill")
                    .font(.system(size: 150))
                    .foregroundColor(.white.opacity(0.6))
                    .offset(x: -150 + cloudOffset, y: -250)
                
                Image(systemName: "cloud.fill")
                    .font(.system(size: 120))
                    .foregroundColor(.white.opacity(0.4))
                    .offset(x: 100 - cloudOffset, y: -350)
            }
            .onAppear {
                withAnimation(.linear(duration: 20).repeatForever(autoreverses: true)) {
                    cloudOffset = 50
                }
            }
            
            // ✨ 光の粒
            GeometryReader { geometry in
                ZStack {
                    ForEach(particles) { particle in
                        Circle()
                            .fill(Color.white.opacity(particle.opacity))
                            .frame(width: particle.size, height: particle.size)
                            .position(x: particle.x, y: particle.y)
                    }
                }
                .onAppear {
                    makeParticles(in: geometry.size)
                }
            }
            .ignoresSafeArea()
            
            // --- 📖 コンテンツレイヤー ---
            VStack(spacing: 30) {
                Spacer()
                
                // 💡 アイコン・イラスト表示エリア
                ZStack {
                    if step == 0 {
                        // 1枚目：砂時計（システムアイコン）
                        Image(systemName: "hourglass")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                            .transition(.scale.combined(with: .opacity))
                    } else if step == 1 {
                        // 2枚目：自作の芽（MyBud）
                        Image("MyBud")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .transition(.scale.combined(with: .opacity))
                    } else if step == 2 {
                        // 3枚目：自作の4つの花を横並びに！
                        HStack(spacing: 12) {
                            // ※アセット名が異なる場合はここを書き換えてください
                            Image("Flower_Pink")
                                .resizable().scaledToFit().frame(width: 140, height: 140)
                            Image("Flower_Red")
                                .resizable().scaledToFit().frame(width: 140, height: 140)
                            Image("Flower_Blue")
                                .resizable().scaledToFit().frame(width: 140, height: 140)
                            Image("Flower_Yellow")
                                .resizable().scaledToFit().frame(width: 140, height: 140)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .id("illustration_area" + String(step)) // 切り替えアニメーション用ID
                .shadow(color: .green.opacity(0.2), radius: 10)
                
                // テキスト表示
                VStack(spacing: 15) {
                    Text(stories[step].1)
                        .font(.system(.title, design: .rounded)).bold()
                        .foregroundColor(.primary)
                    
                    Text(stories[step].2)
                        .font(.system(.title3, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                .opacity(textOpacity)
                .id("text_area" + String(step))
                
                Spacer()
                
                // ボタン
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        if step < stories.count - 1 {
                            step += 1
                        } else {
                            viewModel.appState = .setup
                        }
                    }
                }) {
                    Text(step == stories.count - 1 ? "Start Journey" : "Next")
                        .font(.headline).bold()
                        .foregroundColor(.white)
                        .frame(width: 200, height: 55)
                        .background(Color.green)
                        .cornerRadius(28)
                        .shadow(color: .green.opacity(0.3), radius: 10, y: 5)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.0)) {
                textOpacity = 1.0
            }
        }
    }
    
    // 光の粒を生成
    func makeParticles(in size: CGSize) {
        for _ in 0..<25 {
            particles.append(LightParticle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 3...7),
                opacity: Double.random(in: 0.2...0.6),
                speed: Double.random(in: 3.0...6.0)
            ))
        }
    }
}
