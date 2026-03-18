//
//  KizunaModel.swift
//  KizunaTree
//
//  Created by すさきひとむ on 2026/02/26.
//

import SwiftUI

enum Mood: String, CaseIterable, Identifiable,Codable {
    case happy = "Pink"
    case thanks = "Red"
    case report = "Blue"
    case Good_Job = "Yellow"
    
    var id: String { self.rawValue }
    
    // 表示用の名前（ボタンなどに使う）
    var displayName: String {
        switch self {
        case .happy: return "Happy"
        case .thanks: return "Thanks"
        case .report: return "Note"
        case .Good_Job: return "Great"
        }
    }
    
    var color: Color {
        switch self {
        case .happy: return Color(hex: "FF69B4")
        case .thanks: return Color(hex: "FF0000")
        case .report: return .blue
        case .Good_Job: return .yellow
        }
    }
}
// ViewModelの状態を管理する列挙型
enum AppState {
    case home
    case introduction
    case setup
    case login
    case garden
    case album
}

struct UserProfile: Identifiable, Equatable, Codable {
    var id: UUID = UUID()
    var name: String = ""
    var icon: String = "person.fill"
}

struct QuestionBud: Identifiable, Codable {
    
   
    
    let id:UUID
    
    let senderID: UUID
    let senderName: String
    let receiverID: UUID // 💡 送り先のユーザーのIDを持たせる
    let text: String
    let mood: Mood
    var positionX: Double
    var positionY: Double
    var answer: String = ""
    var isAnswered: Bool = false
    let date: Date = Date()
}


