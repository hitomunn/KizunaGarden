//
//  File.swift
//  KizunaGarden
//
//  Created by すさきひとむ on 2026/02/28.
//

import SwiftUI

struct FlowerDetailOverlay: View {
    let bud: QuestionBud
    var onClose: () -> Void
    
    var body: some View {
        ZStack {
            // 背景のぼかし
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onClose() }
            
            VStack(spacing: 25) {
                // クローズアップされたお花
                Image("Flower_\(bud.mood.rawValue)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 280, height: 280)
                    .shadow(color: bud.mood.color.opacity(0.4), radius: 30)
                    .padding(.top, 40)
                
                // メッセージカード
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Question from \(bud.senderName)")
                            .font(.caption).bold().foregroundColor(.secondary)
                        Text(bud.text)
                            .font(.system(.title3, design: .rounded)).bold()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Kizuna Reply")
                            .font(.caption).bold().foregroundColor(.secondary)
                        Text(bud.answer)
                            .font(.system(.body, design: .rounded))
                            .lineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(25)
                .background(.ultraThinMaterial)
                .cornerRadius(24)
                .padding(.horizontal, 30)
                
                // 閉じるボタン
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.bottom, 20)
            }
        }
        .transition(.asymmetric(
            insertion: .scale(scale: 0.9).combined(with: .opacity),
            removal: .opacity
        ))
    }
}
