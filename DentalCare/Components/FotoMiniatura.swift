//
//  FotoMiniatura.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: foto cuadrada recortada para galerías.
//

import SwiftUI

struct FotoMiniatura: View {
    var foto: FotoProgreso

    var body: some View {
        Color.heather.opacity(0.4)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let imagen = UIImage(data: foto.imagen) {
                    Image(uiImage: imagen)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "photo")
                        .foregroundStyle(Color.blueLagoon)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
