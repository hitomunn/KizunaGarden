//
//  KizunaTreeApp.swift
//  KizunaTree
//
//  Created by すさきひとむ on 2026/02/26.
//

import SwiftUI

@main
struct KizunaTreeApp: App {
    // アプリが起動している間、ずっと保持される唯一のデータ源(ViewModel)を作成
    @StateObject private var viewModel = GardenViewModel()
    
    var body: some Scene {
        WindowGroup {
            // メインのViewに、作成したviewModelを注入して起動する
           KizunaGardenView(viewModel: viewModel)
        }
    }
}
