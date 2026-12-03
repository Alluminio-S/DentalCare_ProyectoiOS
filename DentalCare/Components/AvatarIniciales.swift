//
//  AvatarIniciales.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: círculo con las iniciales del paciente.
//

import SwiftUI

struct AvatarIniciales: View {
    var iniciales: String
    var tamano: CGFloat = 50
    var conBorde: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.scooter, .blueLagoon],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(iniciales)
                .font(.system(size: tamano * 0.38, weight: .bold, design: .rounded))
                .foregroundStyle(Color.alabaster)
        }
        .frame(width: tamano, height: tamano)
        .overlay(
            Circle().stroke(Color.alabaster, lineWidth: conBorde ? 3 : 0)
        )
    }
}

#Preview {
    AvatarIniciales(iniciales: "AR", tamano: 80)
}
