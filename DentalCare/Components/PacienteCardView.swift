//
//  PacienteCardView.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: tarjeta con el resumen de un paciente.
//  Se usa en Pacientes, Inicio, Agenda y Adeudos.
//

import SwiftUI

struct PacienteCardView: View {
    var paciente: Paciente

    var body: some View {
        HStack(spacing: 14) {
            AvatarIniciales(iniciales: paciente.iniciales)

            VStack(alignment: .leading, spacing: 4) {
                Text(paciente.nombreCompleto)
                    .font(.headline)
                    .foregroundStyle(Color.sapphire)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Image(systemName: paciente.citaVencida ? "exclamationmark.triangle.fill" : "calendar.badge.clock")
                    Text(Formato.textoCita(de: paciente))
                }
                .font(.caption)
                .foregroundStyle(Color.blueLagoon)

                HStack(spacing: 4) {
                    Image(systemName: "clock.arrow.circlepath")
                    Text("Inicio: \(Formato.fecha(paciente.fechaInicio))")
                }
                .font(.caption)
                .foregroundStyle(Color.blueLagoon.opacity(0.75))
            }

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 6) {
                if paciente.tieneAdeudo {
                    EtiquetaEstado(
                        texto: Formato.dinero(paciente.saldo),
                        icono: "exclamationmark.circle.fill",
                        estilo: .alerta
                    )
                } else {
                    EtiquetaEstado(texto: "Al corriente", icono: "checkmark.circle.fill", estilo: .exito)
                }

                if !paciente.tratamientoActivo {
                    EtiquetaEstado(texto: "Finalizado", icono: "flag.checkered", estilo: .neutro)
                }
            }

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(Color.heather)
        }
        .tarjeta()
    }
}

#Preview {
    PacienteCardView(paciente: DatosEjemplo.pacienteEjemplo)
        .padding()
        .fondoPantalla()
        .modelContainer(DatosEjemplo.contenedorPreview)
}
