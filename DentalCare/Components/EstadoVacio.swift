//
//  EstadoVacio.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: mensaje cuando una lista no tiene elementos.
//

import SwiftUI

struct EstadoVacio: View {
    var icono: String
    var titulo: String
    var mensaje: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icono)
                .font(.system(size: 40))
                .foregroundStyle(Color.heather)
            Text(titulo)
                .font(.headline)
                .foregroundStyle(Color.sapphire)
            Text(mensaje)
                .font(.subheadline)
                .foregroundStyle(Color.blueLagoon)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

#Preview {
    EstadoVacio(icono: "calendar", titulo: "Sin citas", mensaje: "No hay citas para este día.")
}
