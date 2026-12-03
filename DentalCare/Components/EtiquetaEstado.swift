//
//  EtiquetaEstado.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: etiqueta tipo "píldora" para mostrar estados
//  (adeudo, al corriente, finalizado...).
//

import SwiftUI

struct EtiquetaEstado: View {
    enum Estilo {
        case alerta     // Adeudos
        case exito      // Al corriente
        case neutro     // Información
    }

    var texto: String
    var icono: String
    var estilo: Estilo = .neutro

    private var colorFondo: Color {
        switch estilo {
        case .alerta: return Color.sapphire
        case .exito: return Color.scooter.opacity(0.18)
        case .neutro: return Color.heather.opacity(0.55)
        }
    }

    private var colorTexto: Color {
        switch estilo {
        case .alerta: return Color.alabaster
        case .exito: return Color.blueLagoon
        case .neutro: return Color.sapphire
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icono)
            Text(texto)
                .lineLimit(1)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(colorTexto)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(colorFondo)
        .clipShape(Capsule())
    }
}

#Preview {
    VStack {
        EtiquetaEstado(texto: "$1,200.00", icono: "exclamationmark.circle.fill", estilo: .alerta)
        EtiquetaEstado(texto: "Al corriente", icono: "checkmark.circle.fill", estilo: .exito)
        EtiquetaEstado(texto: "Finalizado", icono: "flag.checkered", estilo: .neutro)
    }
}
