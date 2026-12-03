//
//  DentalCareApp.swift
//  DentalCare
//
//  DentalCare: registro de pacientes de ortodoncia para la Dra. Martha.
//

import SwiftUI
import SwiftData
import UIKit

@main
struct DentalCareApp: App {

    init() {
        // Barra de pestañas con los colores de la paleta
        let barra = UITabBarAppearance()
        barra.configureWithOpaqueBackground()
        barra.backgroundColor = UIColor(Color.alabaster)
        UITabBar.appearance().standardAppearance = barra
        UITabBar.appearance().scrollEdgeAppearance = barra

        // Pickers segmentados con los colores de la paleta
        UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(Color.scooter)
        UISegmentedControl.appearance().setTitleTextAttributes(
            [.foregroundColor: UIColor(Color.alabaster)], for: .selected
        )
        UISegmentedControl.appearance().setTitleTextAttributes(
            [.foregroundColor: UIColor(Color.sapphire)], for: .normal
        )
    }

    var body: some Scene {
        WindowGroup {
            LoginView()
                .preferredColorScheme(.light)                     // La paleta está pensada en modo claro
                .environment(\.locale, Locale(identifier: "es_MX")) // Calendarios en español
                .fontDesign(.rounded)
        }
        .modelContainer(for: [Paciente.self, Movimiento.self, FotoProgreso.self])
    }
}
