//
//  TituloSeccion.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: título de sección con ícono.
//

import SwiftUI

struct TituloSeccion: View {
    var texto: String
    var icono: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icono)
                .foregroundStyle(Color.scooter)
            Text(texto)
                .font(.headline)
                .foregroundStyle(Color.sapphire)
            Spacer()
        }
    }
}

#Preview {
    TituloSeccion(texto: "Citas de hoy", icono: "calendar")
        .padding()
}
