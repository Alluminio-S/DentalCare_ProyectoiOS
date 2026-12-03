//
//  EncabezadoView.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: encabezado con degradado que se usa
//  en la parte superior de cada pestaña.
//

import SwiftUI

struct EncabezadoView: View {
    var titulo: String
    var subtitulo: String
    var icono: String? = nil              // Ícono del botón opcional de la derecha
    var accion: (() -> Void)? = nil       // Qué hace ese botón

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(subtitulo)
                    .font(.subheadline)
                    .foregroundStyle(Color.alabaster.opacity(0.85))
                Text(titulo)
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(Color.alabaster)
            }

            Spacer()

            if let icono, let accion {
                Button(action: accion) {
                    Image(systemName: icono)
                        .font(.title3.bold())
                        .foregroundStyle(Color.sapphire)
                        .frame(width: 48, height: 48)
                        .background(Color.alabaster)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .topTrailing) {
            // Logo decorativo de fondo
            Image("logoClaro")
                .resizable()
                .scaledToFit()
                .frame(width: 120)
                .opacity(0.08)
                .offset(x: 20, y: -10)
        }
        .background {
            LinearGradient(
                colors: [.sapphire, .blueLagoon],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28))
            .ignoresSafeArea(edges: .top)
        }
    }
}

#Preview {
    VStack {
        EncabezadoView(titulo: "Pacientes", subtitulo: "Expedientes de ortodoncia", icono: "plus") { }
        Spacer()
    }
}
