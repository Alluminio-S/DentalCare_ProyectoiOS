//
//  AgendaView.swift
//  DentalCare
//
//  Calendario para ver qué pacientes tienen cita en un día.
//

import SwiftUI
import SwiftData

struct AgendaView: View {
    @Query(sort: \Paciente.nombreCompleto) private var pacientes: [Paciente]

    @State private var diaSeleccionado = Date.now

    private var citasDelDia: [Paciente] {
        pacientes
            .filter { $0.tieneProximaCita && Calendar.current.isDate($0.proximaCita, inSameDayAs: diaSeleccionado) }
            .sorted { $0.proximaCita < $1.proximaCita }
    }

    private var proximaSemana: [Paciente] {
        let hoy = Calendar.current.startOfDay(for: .now)
        let enSieteDias = Calendar.current.date(byAdding: .day, value: 7, to: hoy) ?? hoy
        return pacientes
            .filter { $0.tieneProximaCita && $0.proximaCita >= hoy && $0.proximaCita < enSieteDias }
            .sorted { $0.proximaCita < $1.proximaCita }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                EncabezadoView(titulo: "Agenda", subtitulo: "Citas de tus pacientes")

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Calendario
                        DatePicker(
                            "Día",
                            selection: $diaSeleccionado,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .tint(Color.scooter)
                        .tarjeta()

                        // Citas del día elegido
                        VStack(alignment: .leading, spacing: 12) {
                            TituloSeccion(texto: "Citas del \(Formato.fecha(diaSeleccionado))", icono: "clock")

                            if citasDelDia.isEmpty {
                                EstadoVacio(icono: "calendar", titulo: "Sin citas", mensaje: "No hay pacientes agendados este día.")
                                    .tarjeta()
                            } else {
                                ForEach(citasDelDia) { paciente in
                                    HStack(alignment: .center, spacing: 10) {
                                        Text(Formato.hora(paciente.proximaCita))
                                            .font(.caption.bold())
                                            .foregroundStyle(Color.alabaster)
                                            .frame(width: 66)
                                            .padding(.vertical, 8)
                                            .background(Color.blueLagoon)
                                            .clipShape(RoundedRectangle(cornerRadius: 10))

                                        enlace(a: paciente)
                                    }
                                }
                            }
                        }

                        // Próximos 7 días
                        VStack(alignment: .leading, spacing: 12) {
                            TituloSeccion(texto: "Próximos 7 días", icono: "calendar.badge.clock")
                            if proximaSemana.isEmpty {
                                EstadoVacio(icono: "calendar", titulo: "Semana libre", mensaje: "No hay citas en los próximos 7 días.")
                                    .tarjeta()
                            } else {
                                ForEach(proximaSemana) { paciente in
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
        }
    }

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
    AgendaView()
        .modelContainer(DatosEjemplo.contenedorPreview)
}
