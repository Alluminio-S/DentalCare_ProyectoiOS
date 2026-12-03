//
//  Formato.swift
//  DentalCare
//
//  Funciones de apoyo para mostrar dinero, fechas y textos en español.
//

import Foundation

enum Formato {
    static let mexico = Locale(identifier: "es_MX")

    /// 1250.5 -> "$1,250.50"
    static func dinero(_ valor: Double) -> String {
        valor.formatted(.currency(code: "MXN").locale(mexico))
    }

    /// "12 mar 2024"
    static func fecha(_ fecha: Date) -> String {
        fecha.formatted(.dateTime.day().month(.abbreviated).year().locale(mexico))
    }

    /// "martes, 1 de diciembre"
    static func fechaLarga(_ fecha: Date) -> String {
        fecha.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(mexico))
    }

    /// "4:30 p.m."
    static func hora(_ fecha: Date) -> String {
        fecha.formatted(.dateTime.hour().minute().locale(mexico))
    }

    /// "Hoy, 4:30 p.m." / "Mañana, 10:00 a.m." / "12 mar 2026 · 4:30 p.m."
    static func cita(_ fecha: Date) -> String {
        let calendario = Calendar.current
        if calendario.isDateInToday(fecha) {
            return "Hoy, \(hora(fecha))"
        } else if calendario.isDateInTomorrow(fecha) {
            return "Mañana, \(hora(fecha))"
        } else {
            return "\(Formato.fecha(fecha)) · \(hora(fecha))"
        }
    }

    /// Texto corto de la cita de un paciente para las tarjetas
    static func textoCita(de paciente: Paciente) -> String {
        if !paciente.tieneProximaCita {
            return "Sin cita agendada"
        } else if paciente.citaVencida {
            return "Cita pasada: \(fecha(paciente.proximaCita))"
        } else {
            return cita(paciente.proximaCita)
        }
    }

    /// "1 año y 3 meses" desde el inicio del tratamiento
    static func duracion(desde inicio: Date, hasta fin: Date = .now) -> String {
        if inicio > fin {
            return "Inicia el \(fecha(inicio))"
        }
        let componentes = Calendar.current.dateComponents([.year, .month], from: inicio, to: fin)
        let anios = componentes.year ?? 0
        let meses = componentes.month ?? 0

        if anios == 0 && meses == 0 {
            return "Menos de un mes"
        }
        var partes: [String] = []
        if anios > 0 { partes.append(anios == 1 ? "1 año" : "\(anios) años") }
        if meses > 0 { partes.append(meses == 1 ? "1 mes" : "\(meses) meses") }
        return partes.joined(separator: " y ")
    }

    /// Convierte lo escrito en un TextField a número ("$1,250.50" -> 1250.5)
    static func numero(_ texto: String) -> Double {
        let limpio = texto.filter { "0123456789.".contains($0) }
        return Double(limpio) ?? 0
    }

    /// Fecha sugerida para la siguiente cita: en 4 semanas a las 10:00 a.m.
    static func sugerenciaCita(semanas: Int = 4) -> Date {
        let calendario = Calendar.current
        let dia = calendario.date(byAdding: .day, value: semanas * 7, to: .now) ?? .now
        return calendario.date(bySettingHour: 10, minute: 0, second: 0, of: dia) ?? dia
    }
}
