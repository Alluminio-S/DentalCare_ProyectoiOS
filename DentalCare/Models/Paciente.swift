//
//  Paciente.swift
//  DentalCare
//
//  Modelo principal: un paciente de ortodoncia con su historial
//  de consultas/pagos y sus fotos de progreso.
//

import Foundation
import SwiftData

@Model
class Paciente {
    // Propiedades que se guardan en la base de datos
    var nombreCompleto: String
    var fechaNacimiento: Date
    var fechaInicio: Date          // Día que inició el tratamiento
    var telefono: String
    var tipoTratamiento: String
    var tieneProximaCita: Bool
    var proximaCita: Date
    var tratamientoActivo: Bool
    var notas: String
    var fechaRegistro: Date

    // Relaciones: si se borra el paciente, se borran sus movimientos y fotos
    @Relationship(deleteRule: .cascade, inverse: \Movimiento.paciente)
    var movimientos: [Movimiento] = []

    @Relationship(deleteRule: .cascade, inverse: \FotoProgreso.paciente)
    var fotos: [FotoProgreso] = []

    init(
        nombreCompleto: String,
        fechaNacimiento: Date = .now,
        fechaInicio: Date = .now,
        telefono: String = "",
        tipoTratamiento: String = "Brackets metálicos",
        tieneProximaCita: Bool = false,
        proximaCita: Date = .now,
        tratamientoActivo: Bool = true,
        notas: String = ""
    ) {
        self.nombreCompleto = nombreCompleto
        self.fechaNacimiento = fechaNacimiento
        self.fechaInicio = fechaInicio
        self.telefono = telefono
        self.tipoTratamiento = tipoTratamiento
        self.tieneProximaCita = tieneProximaCita
        self.proximaCita = proximaCita
        self.tratamientoActivo = tratamientoActivo
        self.notas = notas
        self.fechaRegistro = .now
    }

    // Opciones para el Picker de tipo de tratamiento
    static let tiposTratamiento = [
        "Brackets metálicos",
        "Retenedores",
        "Extracción de terceros molares",
        "Limpieza dental"
    ]

    // MARK: - Propiedades calculadas (no se guardan, se calculan al momento)

    /// Suma de lo que se ha cobrado en consultas
    var totalCobrado: Double {
        movimientos.reduce(0) { $0 + $1.costo }
    }

    /// Suma de todo lo que el paciente ha pagado
    var totalPagado: Double {
        movimientos.reduce(0) { $0 + $1.pagado }
    }

    /// Positivo = el paciente debe. Negativo = tiene saldo a favor.
    var saldo: Double {
        totalCobrado - totalPagado
    }

    var tieneAdeudo: Bool {
        saldo > 0.009
    }

    var edad: Int {
        Calendar.current.dateComponents([.year], from: fechaNacimiento, to: .now).year ?? 0
    }

    var iniciales: String {
        let partes = nombreCompleto.split(separator: " ")
        let letras = partes.prefix(2).compactMap { $0.first }
        return String(letras).uppercased()
    }

    /// La cita ya pasó y no se ha actualizado
    var citaVencida: Bool {
        tieneProximaCita && proximaCita < Calendar.current.startOfDay(for: .now)
    }

    /// Pacientes activos sin cita o con una cita que ya pasó
    var requiereSeguimiento: Bool {
        tratamientoActivo && (!tieneProximaCita || citaVencida)
    }

    var citaEsHoy: Bool {
        tieneProximaCita && Calendar.current.isDateInToday(proximaCita)
    }

    var movimientosOrdenados: [Movimiento] {
        movimientos.sorted { $0.fecha > $1.fecha }
    }

    var fotosOrdenadas: [FotoProgreso] {
        fotos.sorted { $0.fecha < $1.fecha }
    }

    var ultimoPago: Movimiento? {
        movimientosOrdenados.first { $0.pagado > 0 }
    }
}
