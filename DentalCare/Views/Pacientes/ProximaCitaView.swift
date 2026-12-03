//
//  ProximaCitaView.swift
//  DentalCare
//
//  Hoja modal para agendar o cambiar la próxima cita del paciente.
//

import SwiftUI
import SwiftData

struct ProximaCitaView: View {
    @Environment(\.dismiss) private var dismiss

    let paciente: Paciente

    @State private var fecha: Date

    init(paciente: Paciente) {
        self.paciente = paciente
        // Si ya tiene una cita futura se muestra esa; si no, se sugiere una en 4 semanas
        let inicial = paciente.tieneProximaCita && paciente.proximaCita > .now
            ? paciente.proximaCita
            : Formato.sugerenciaCita()
        _fecha = State(initialValue: inicial)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(paciente.nombreCompleto)
                        .font(.headline)
                        .foregroundStyle(Color.sapphire)

                    DatePicker(
                        "Fecha y hora de la cita",
                        selection: $fecha,
                        in: Calendar.current.startOfDay(for: .now)...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.graphical)
                    .tint(Color.scooter)
                    .tarjeta()

                    Text("Cita: \(Formato.cita(fecha))")
                        .font(.headline)
                        .foregroundStyle(Color.sapphire)

                    BotonPrincipal(titulo: "Guardar cita", icono: "calendar.badge.checkmark") {
                        paciente.tieneProximaCita = true
                        paciente.proximaCita = fecha
                        dismiss()
                    }

                    if paciente.tieneProximaCita {
                        BotonPrincipal(titulo: "Quitar cita", icono: "calendar.badge.minus", estilo: .contorno) {
                            paciente.tieneProximaCita = false
                            dismiss()
                        }
                    }
                }
                .padding()
            }
            .fondoPantalla()
            .navigationTitle("Próxima cita")
            .navigationBarTitleDisplayMode(.inline)
            .estiloBarraNavegacion()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ProximaCitaView(paciente: DatosEjemplo.pacienteEjemplo)
        .modelContainer(DatosEjemplo.contenedorPreview)
}
