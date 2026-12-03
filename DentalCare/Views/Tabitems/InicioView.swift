//
//  InicioView.swift
//  DentalCare
//
//  Resumen del día: citas de hoy, pacientes que requieren seguimiento
//  y pacientes con adeudo.
//

import SwiftUI
import SwiftData

struct InicioView: View {
    @Binding var sesionIniciada: Bool

    @Query(sort: \Paciente.nombreCompleto) private var pacientes: [Paciente]

    @State private var confirmarSalida = false

    private var columnas: [GridItem] {
        [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    }

    // MARK: - Datos calculados

    private var activos: [Paciente] {
        pacientes.filter { $0.tratamientoActivo }
    }

    private var citasHoy: [Paciente] {
        pacientes
            .filter { $0.citaEsHoy }
            .sorted { $0.proximaCita < $1.proximaCita }
    }

    private var proximasCitas: [Paciente] {
        let finDeHoy = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: .now)) ?? .now
        return pacientes
            .filter { $0.tieneProximaCita && $0.proximaCita >= finDeHoy }
            .sorted { $0.proximaCita < $1.proximaCita }
    }

    private var seguimiento: [Paciente] {
        pacientes.filter { $0.requiereSeguimiento }
    }

    private var conAdeudo: [Paciente] {
        pacientes.filter { $0.tieneAdeudo }
    }

    // MARK: - Vista

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                EncabezadoView(
                    titulo: "Dra. Martha",
                    subtitulo: "Hola, hoy es \(Formato.fechaLarga(.now))",
                    icono: "rectangle.portrait.and.arrow.right"
                ) {
                    confirmarSalida = true
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        // Resumen en tarjetas
                        LazyVGrid(columns: columnas, spacing: 14) {
                            TarjetaResumen(titulo: "Pacientes en tratamiento", valor: "\(activos.count)", icono: "person.2.fill")
                            TarjetaResumen(titulo: "Citas para hoy", valor: "\(citasHoy.count)", icono: "calendar", color: .blueLagoon)
                            TarjetaResumen(titulo: "Pacientes con adeudo", valor: "\(conAdeudo.count)", icono: "dollarsign", color: .sapphire)
                            TarjetaResumen(titulo: "Requieren seguimiento", valor: "\(seguimiento.count)", icono: "exclamationmark.triangle.fill", color: .scooter)
                        }

                        // Citas de hoy
                        VStack(alignment: .leading, spacing: 12) {
                            TituloSeccion(texto: "Citas de hoy", icono: "calendar.badge.clock")
                            if citasHoy.isEmpty {
                                EstadoVacio(icono: "cup.and.saucer.fill", titulo: "Sin citas hoy", mensaje: "No hay pacientes agendados para hoy.")
                                    .tarjeta()
                            } else {
                                ForEach(citasHoy) { paciente in
                                    enlace(a: paciente)
                                }
                            }
                        }

                        // Seguimiento
                        if !seguimiento.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                TituloSeccion(texto: "Requieren seguimiento", icono: "exclamationmark.triangle.fill")
                                Text("Pacientes en tratamiento sin cita agendada o que no asistieron a su última cita.")
                                    .font(.caption)
                                    .foregroundStyle(Color.blueLagoon)
                                ForEach(seguimiento.prefix(5)) { paciente in
                                    enlace(a: paciente)
                                }
                            }
                        }

                        // Próximas citas
                        if !proximasCitas.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                TituloSeccion(texto: "Próximas citas", icono: "calendar")
                                ForEach(proximasCitas.prefix(5)) { paciente in
                                    enlace(a: paciente)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .fondoPantalla()
            .toolbar(.hidden, for: .navigationBar)
            .alert("¿Cerrar sesión?", isPresented: $confirmarSalida) {
                Button("Cancelar", role: .cancel) { }
                Button("Cerrar sesión", role: .destructive) {
                    withAnimation { sesionIniciada = false }
                }
            }
        }
    }

    /// Tarjeta del paciente que lleva a su expediente
    private func enlace(a paciente: Paciente) -> some View {
        NavigationLink {
            PacienteDetalleView(paciente: paciente)
        } label: {
            PacienteCardView(paciente: paciente)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    InicioView(sesionIniciada: .constant(true))
        .modelContainer(DatosEjemplo.contenedorPreview)
}
