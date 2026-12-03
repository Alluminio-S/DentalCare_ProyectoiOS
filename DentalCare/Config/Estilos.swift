//
//  Estilos.swift
//  DentalCare
//
//  Paleta de 5 colores (definidos en Assets.xcassets):
//  scooter    #2F9D94  -> acciones principales, acentos
//  alabaster  #F7F6F2  -> fondos de tarjetas, texto sobre fondos oscuros
//  heather    #BCC5CC  -> bordes, fondos suaves
//  blueLagoon #025F67  -> textos secundarios, degradados
//  sapphire   #063154  -> textos principales, encabezados, adeudos
//
//  Aquí se guardan modificadores reutilizables para que toda la app
//  se vea igual.
//

import SwiftUI

/// Fondo general de las pantallas
struct FondoPantalla: ViewModifier {
    func body(content: Content) -> some View {
        content.background(
            ZStack {
                Color.alabaster
                Color.heather.opacity(0.3)
            }
            .ignoresSafeArea()
        )
    }
}

/// Caja blanca con esquinas redondeadas y sombra suave
struct EstiloTarjeta: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.alabaster)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: Color.sapphire.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

/// Barra de navegación color sapphire con texto claro
struct EstiloBarraNavegacion: ViewModifier {
    func body(content: Content) -> some View {
        content
            .toolbarBackground(Color.sapphire, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

extension View {
    func fondoPantalla() -> some View {
        modifier(FondoPantalla())
    }

    func tarjeta() -> some View {
        modifier(EstiloTarjeta())
    }

    func estiloBarraNavegacion() -> some View {
        modifier(EstiloBarraNavegacion())
    }
}
