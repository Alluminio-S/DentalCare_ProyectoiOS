//
//  AdeudosView.swift
//  DentalCare
//
//  Lista de pacientes que deben dinero y cuándo fue su último pago.
//

import SwiftUI
import SwiftData

struct AdeudosView: View {
    @Query(sort: \Paciente.nombreCompleto) private var pacientes: [Paciente]

    // Pacientes que deben, ordenados por nombre
    private var conAdeudo: [Paciente] {
        pacientes.filter { $0.tieneAdeudo }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                EncabezadoView(
                    titulo: "Adeudos",
                    subtitulo: conAdeudo.count == 1 ? "1 paciente con pago pendiente" : "\(conAdeudo.count) pacientes con pago pendiente"
                )

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if conAdeudo.isEmpty {
                            EstadoVacio(
                                icono: "checkmark.seal.fill",
                                titulo: "Todo al corriente",
                                mensaje: "Ningún paciente tiene pagos pendientes."
                            )
                            .tarjeta()
                        } else {
                            ForEach(conAdeudo) { paciente in
                                NavigationLink {
                                    PacienteDetalleView(paciente: paciente)
                                } label: {
                                    VStack(alignment: .leading, spacing: 0) {
                                        PacienteCardView(paciente: paciente)
                                        if let pago = paciente.ultimoPago {
                                            Text("Último pago: \(Formato.dinero(pago.pagado)) el \(Formato.fecha(pago.fecha))")
                                                .font(.caption)
                                                .foregroundStyle(Color.blueLagoon)
                                                .padding(.horizontal, 16)
                                                .padding(.top, 6)
                                        } else {
                                            Text("Aún no ha hecho ningún pago")
                                                .font(.caption)
                                                .foregroundStyle(Color.blueLagoon)
                                                .padding(.horizontal, 16)
                                                .padding(.top, 6)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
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
}

#Preview {
    AdeudosView()
        .modelContainer(DatosEjemplo.contenedorPreview)
}
