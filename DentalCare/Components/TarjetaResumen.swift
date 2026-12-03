//
//  TarjetaResumen.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: cuadro con un dato importante
//  (pacientes activos, citas de hoy, pacientes con adeudo...).
//

import SwiftUI

struct TarjetaResumen: View {
    var titulo: String
    var valor: String
    var icono: String
    var color: Color = .scooter

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icono)
                .font(.title3)
                .foregroundStyle(Color.alabaster)
                .frame(width: 40, height: 40)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(valor)
                .font(.title2.bold())
                .foregroundStyle(Color.sapphire)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(titulo)
                .font(.caption)
                .foregroundStyle(Color.blueLagoon)
                .lineLimit(2, reservesSpace: true)
        }
        .tarjeta()
    }
}

#Preview {
    HStack {
        TarjetaResumen(titulo: "Pacientes activos", valor: "24", icono: "person.2.fill")
        TarjetaResumen(titulo: "Por cobrar", valor: "$8,400.00", icono: "dollarsign", color: .sapphire)
    }
    .padding()
}
