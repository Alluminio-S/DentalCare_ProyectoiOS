//
//  DatosEjemplo.swift
//  DentalCare
//
//  Datos de prueba (mock) para los Previews y para el botón
//  "Cargar pacientes de ejemplo" cuando la app está vacía.
//

import Foundation
import SwiftData

@MainActor
enum DatosEjemplo {

    /// Base de datos en memoria con pacientes de ejemplo, solo para los #Preview
    static let contenedorPreview: ModelContainer = {
        let configuracion = ModelConfiguration(isStoredInMemoryOnly: true)
        let contenedor = try! ModelContainer(
            for: Paciente.self, Movimiento.self, FotoProgreso.self,
            configurations: configuracion
        )
        cargar(en: contenedor.mainContext)
        return contenedor
    }()

    /// Primer paciente de la base de ejemplo (para previews de detalle)
    static var pacienteEjemplo: Paciente {
        let descriptor = FetchDescriptor<Paciente>(sortBy: [SortDescriptor(\.nombreCompleto)])
        let pacientes = (try? contenedorPreview.mainContext.fetch(descriptor)) ?? []
        return pacientes.first ?? Paciente(nombreCompleto: "Paciente de prueba")
    }

    // MARK: - Ayudantes de fechas

    private static func dias(_ cantidad: Int, hora: Int = 10, minuto: Int = 0) -> Date {
        let calendario = Calendar.current
        let dia = calendario.date(byAdding: .day, value: cantidad, to: .now) ?? .now
        return calendario.date(bySettingHour: hora, minute: minuto, second: 0, of: dia) ?? dia
    }

    private static func anios(_ cantidad: Int) -> Date {
        Calendar.current.date(byAdding: .year, value: -cantidad, to: .now) ?? .now
    }

    private static func meses(_ cantidad: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: -cantidad, to: .now) ?? .now
    }

    // MARK: - Carga de datos

    static func cargar(en contexto: ModelContext) {
        // 1. Cita hoy, con adeudo
        let ana = Paciente(
            nombreCompleto: "Ana Sofía Ramírez López",
            fechaNacimiento: anios(15),
            fechaInicio: meses(14),
            telefono: "477 123 4567",
            tipoTratamiento: "Brackets metálicos",
            tieneProximaCita: true,
            proximaCita: dias(0, hora: 17, minuto: 30),
            notas: "Usa ligas intermaxilares. Mamá paga las consultas."
        )
        agregar(ana, contexto: contexto, movimientos: [
            Movimiento(fecha: meses(14), tipo: "Consulta", concepto: "Colocación de brackets", costo: 6000, pagado: 3000),
            Movimiento(fecha: meses(13), tipo: "Consulta", concepto: "Ajuste mensual", costo: 600, pagado: 600),
            Movimiento(fecha: meses(12), tipo: "Abono", concepto: "Abono a colocación", costo: 0, pagado: 1500),
            Movimiento(fecha: meses(1), tipo: "Consulta", concepto: "Ajuste mensual", costo: 600, pagado: 0)
        ])

        // 2. Al corriente, cita en unos días
        let diego = Paciente(
            nombreCompleto: "Diego Hernández Castro",
            fechaNacimiento: anios(22),
            fechaInicio: meses(8),
            telefono: "477 987 6543",
            tipoTratamiento: "Brackets metálicos",
            tieneProximaCita: true,
            proximaCita: dias(3, hora: 12)
        )
        agregar(diego, contexto: contexto, movimientos: [
            Movimiento(fecha: meses(8), tipo: "Consulta", concepto: "Colocación de brackets", costo: 8000, pagado: 8000),
            Movimiento(fecha: meses(1), tipo: "Consulta", concepto: "Ajuste mensual", costo: 700, pagado: 700)
        ])

        // 3. Cita vencida (no regresó) y con adeudo -> requiere seguimiento
        let valeria = Paciente(
            nombreCompleto: "Valeria Martínez Ruiz",
            fechaNacimiento: anios(13),
            fechaInicio: anios(2),
            telefono: "477 555 0101",
            tipoTratamiento: "Brackets metálicos",
            tieneProximaCita: true,
            proximaCita: dias(-20, hora: 16)
        )
        agregar(valeria, contexto: contexto, movimientos: [
            Movimiento(fecha: anios(2), tipo: "Consulta", concepto: "Colocación de brackets", costo: 7000, pagado: 2000),
            Movimiento(fecha: meses(3), tipo: "Consulta", concepto: "Ajuste mensual", costo: 600, pagado: 300)
        ])

        // 4. Sin cita agendada -> requiere seguimiento
        let jorge = Paciente(
            nombreCompleto: "Jorge Luis Pérez Gómez",
            fechaNacimiento: anios(30),
            fechaInicio: meses(5),
            telefono: "477 222 3344",
            tipoTratamiento: "Extracción de terceros molares"
        )
        agregar(jorge, contexto: contexto, movimientos: [
            Movimiento(fecha: meses(5), tipo: "Consulta", concepto: "Extracción de terceros molares", costo: 4500, pagado: 3000)
        ])

        // 5. Tratamiento finalizado
        let camila = Paciente(
            nombreCompleto: "Camila Torres Medina",
            fechaNacimiento: anios(19),
            fechaInicio: anios(3),
            tipoTratamiento: "Retenedores",
            tratamientoActivo: false,
            notas: "Terminó tratamiento. Revisión de retenedores cada 6 meses."
        )
        agregar(camila, contexto: contexto, movimientos: [
            Movimiento(fecha: anios(3), tipo: "Consulta", concepto: "Colocación de brackets", costo: 6000, pagado: 6000),
            Movimiento(fecha: meses(2), tipo: "Consulta", concepto: "Retiro y retenedores", costo: 2500, pagado: 2500)
        ])

        // 6. Cita mañana
        let emiliano = Paciente(
            nombreCompleto: "Emiliano Flores Navarro",
            fechaNacimiento: anios(12),
            fechaInicio: meses(2),
            telefono: "477 444 8899",
            tieneProximaCita: true,
            proximaCita: dias(1, hora: 11)
        )
        agregar(emiliano, contexto: contexto, movimientos: [
            Movimiento(fecha: meses(2), tipo: "Consulta", concepto: "Colocación de brackets", costo: 6000, pagado: 4000),
            Movimiento(fecha: meses(1), tipo: "Abono", concepto: "Abono", costo: 0, pagado: 1000)
        ])
    }

    private static func agregar(_ paciente: Paciente, contexto: ModelContext, movimientos: [Movimiento]) {
        contexto.insert(paciente)
        for movimiento in movimientos {
            contexto.insert(movimiento)
            paciente.movimientos.append(movimiento)
        }
    }
}
