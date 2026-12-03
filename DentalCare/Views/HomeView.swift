//
//  HomeView.swift
//  DentalCare
//
//  Pestañas principales de la app.
//

import SwiftUI

struct HomeView: View {
    @Binding var sesionIniciada: Bool

    var body: some View {
        TabView {
            InicioView(sesionIniciada: $sesionIniciada)
                .tabItem {
                    Label("Inicio", systemImage: "house.fill")
                }

            PacientesView()
                .tabItem {
                    Label("Pacientes", systemImage: "person.2.fill")
                }

            AgendaView()
                .tabItem {
                    Label("Agenda", systemImage: "calendar")
                }

            AdeudosView()
                .tabItem {
                    Label("Adeudos", systemImage: "dollarsign.circle.fill")
                }
        }
        .tint(Color.scooter)
    }
}

#Preview {
    HomeView(sesionIniciada: .constant(true))
        .modelContainer(DatosEjemplo.contenedorPreview)
}
