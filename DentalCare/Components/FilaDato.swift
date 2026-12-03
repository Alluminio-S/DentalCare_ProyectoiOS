//
//  FilaDato.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: renglón "ícono - título - valor"
//  para mostrar los datos del expediente.
//

import SwiftUI

struct FilaDato: View {
    var icono: String
    var titulo: String
    var valor: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icono)
                .foregroundStyle(Color.scooter)
                .frame(width: 24)
            Text(titulo)
                .font(.subheadline)
                .foregroundStyle(Color.blueLagoon)
            Spacer()
            Text(valor)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.sapphire)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    FilaDato(icono: "birthday.cake.fill", titulo: "Nacimiento", valor: "12 mar 2010")
        .padding()
}
