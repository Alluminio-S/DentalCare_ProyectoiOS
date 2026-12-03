//
//  BotonPrincipal.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: botón principal de la app.
//  Tiene dos estilos: relleno (acción principal) y contorno (secundaria).
//

import SwiftUI

struct BotonPrincipal: View {
    enum Estilo {
        case relleno
        case contorno
    }

    var titulo: String
    var icono: String? = nil
    var estilo: Estilo = .relleno
    var accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                if let icono {
                    Image(systemName: icono)
                }
                Text(titulo)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(estilo == .relleno ? Color.alabaster : Color.blueLagoon)
            .background(estilo == .relleno ? Color.scooter : Color.alabaster)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.scooter, lineWidth: estilo == .contorno ? 1.5 : 0)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 12) {
        BotonPrincipal(titulo: "Guardar", icono: "checkmark") { }
        BotonPrincipal(titulo: "Abono", icono: "banknote", estilo: .contorno) { }
    }
    .padding()
}
