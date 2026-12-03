//
//  FotoProgreso.swift
//  DentalCare
//
//  Fotos del avance del tratamiento de cada paciente.
//

import Foundation
import SwiftData
import UIKit

@Model
class FotoProgreso {
    var fecha: Date
    var nota: String

    // externalStorage: SwiftData guarda la imagen como archivo aparte
    // para no hacer pesada la base de datos.
    @Attribute(.externalStorage)
    var imagen: Data

    var paciente: Paciente?

    init(fecha: Date = .now, nota: String = "", imagen: Data) {
        self.fecha = fecha
        self.nota = nota
        self.imagen = imagen
    }

    /// Reduce el tamaño de la foto antes de guardarla (máx. 1600 px por lado)
    static func reducir(_ datos: Data, ladoMaximo: CGFloat = 1600) -> Data {
        guard let imagen = UIImage(data: datos) else { return datos }

        let ladoMayor = max(imagen.size.width, imagen.size.height)
        let escala = min(1, ladoMaximo / ladoMayor)
        let nuevoTamano = CGSize(
            width: imagen.size.width * escala,
            height: imagen.size.height * escala
        )

        let formato = UIGraphicsImageRendererFormat()
        formato.scale = 1
        let reducida = UIGraphicsImageRenderer(size: nuevoTamano, format: formato).image { _ in
            imagen.draw(in: CGRect(origin: .zero, size: nuevoTamano))
        }
        return reducida.jpegData(compressionQuality: 0.75) ?? datos
    }
}
