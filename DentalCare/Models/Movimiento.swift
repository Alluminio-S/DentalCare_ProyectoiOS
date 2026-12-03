//
//  Movimiento.swift
//  DentalCare
//
//  Cada consulta o abono que se registra a un paciente.
//  - Consulta: tiene un costo y lo que el paciente pagó ese día.
//  - Abono: solo un pago para ir quitando la deuda.
//

import Foundation
import SwiftData

@Model
class Movimiento {
    var fecha: Date
    var tipo: String        // "Consulta" o "Abono"
    var concepto: String
    var costo: Double       // Lo que se cobró (0 en un abono)
    var pagado: Double      // Lo que el paciente dio
    var paciente: Paciente?

    init(
        fecha: Date = .now,
        tipo: String,
        concepto: String,
        costo: Double,
        pagado: Double
    ) {
        self.fecha = fecha
        self.tipo = tipo
        self.concepto = concepto
        self.costo = costo
        self.pagado = pagado
    }

    var esAbono: Bool {
        tipo == TipoMovimiento.abono.rawValue
    }

    /// Lo que quedó a deber en esta consulta (si pagó de menos)
    var quedoADeber: Double {
        max(costo - pagado, 0)
    }
}

/// Opciones para el Picker del formulario de movimientos
enum TipoMovimiento: String, CaseIterable, Identifiable {
    case consulta = "Consulta"
    case abono = "Abono"

    var id: String { rawValue }

    var icono: String {
        switch self {
        case .consulta: return "stethoscope"
        case .abono: return "banknote"
        }
    }
}
