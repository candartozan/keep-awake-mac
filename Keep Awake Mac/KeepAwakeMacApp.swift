//
//  Keep_Awake_MacApp.swift
//  Keep Awake Mac
//
//  Created by Candar Tozan on 27.04.2026.
//

import SwiftUI

@main
struct KeepAwakeMacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings{
            EmptyView()
        }
    }
}
