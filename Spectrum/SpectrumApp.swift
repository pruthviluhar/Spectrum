//
//  SpectrumApp.swift
//  Spectrum
//
//  Created by Pruthvi Luhar on 17/09/26.
//

import SwiftUI
import CoreData

@main
struct SpectrumApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
