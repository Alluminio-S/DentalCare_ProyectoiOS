//
//  MovimientoFormView.swift
//  DentalCare
//
//  Hoja modal para registrar una CONSULTA (con su costo y lo que pagó)
//  o un ABONO (pago para ir quitando la deuda).
//

import SwiftUI
import SwiftData

struct MovimientoFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let paciente: Paciente

    @State private var tipo: TipoMovimiento
    @State private var fecha = Date.now
    @State private var concepto = ""
    @State private var costoTexto = ""
    @State private var pagadoTexto = ""
    @State private var pagoCompleto = true
    @State private var agendarCita: Bool
    @State private var fechaCita = Formato.sugerenciaCita()
    @State private var mensajeError = ""

    init(paciente: Paciente, tipoInicial: TipoMovimiento = .consulta) {
        self.paciente = paciente
        _tipo = State(initialValue: tipoInicial)
        _agendarCita = State(initialValue: tipoInicial == .consulta)
    }

    // MARK: - Cálculos en vivo

    private var costo: Double {
        tipo == .consulta ? Formato.numero(costoTexto) : 0
    }

    private var pagado: Double {
        if tipo == .consulta && pagoCompleto {
            return costo
        }
        return Formato.numero(pagadoTexto)
    }

    private var saldoDespues: Double {
        paciente.saldo + costo - pagado
    }

    // MARK: - Vista

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Paciente
                    HStack(spacing: 12) {
                        AvatarIniciales(iniciales: paciente.iniciales, tamano: 44)
                        VStack(alignment: .leading) {
                            Text(paciente.nombreCompleto)
                                .font(.headline)
                                .foregroundStyle(Color.sapphire)
                            Text("Saldo actual: \(Formato.dinero(paciente.saldo))")
                                .font(.caption)
                                .foregroundStyle(Color.blueLagoon)
                        }
                    }

                    // Tipo de movimiento
                    Picker("Tipo", selection: $tipo) {
                        ForEach(TipoMovimiento.allCases) { opcion in
                            Text(opcion.rawValue).tag(opcion)
                        }
                    }
                    .pickerStyle(.segmented)

                    // Datos del cobro
                    VStack(alignment: .leading, spacing: 14) {
                        // La consulta se registra con la fecha de hoy; el abono deja elegir la fecha
                        if tipo == .abono {
                            DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                                .foregroundStyle(Color.sapphire)
                        }

                        CampoTexto(
                            titulo: "Concepto",
                            icono: "text.alignleft",
                            placeholder: tipo == .consulta ? "Ej. Ajuste mensual" : "Ej. Abono a la deuda",
                            texto: $concepto
                        )

                        if tipo == .consulta {
                            CampoTexto(
                                titulo: "Costo de la consulta",
                                icono: "dollarsign",
                                placeholder: "0.00",
                                texto: $costoTexto,
                                teclado: .decimalPad
                            )

                            Toggle("Pagó la consulta completa", isOn: $pagoCompleto)
                                .foregroundStyle(Color.sapphire)
                                .tint(Color.scooter)

                            if !pagoCompleto {
                                CampoTexto(
                                    titulo: "¿Cuánto pagó? (déjalo vacío si no pagó nada)",
                                    icono: "banknote",
                                    placeholder: "0.00",
                                    texto: $pagadoTexto,
                                    teclado: .decimalPad
                                )
                            }
                        } else {
                            CampoTexto(
                                titulo: "Monto del abono",
                                icono: "banknote",
                                placeholder: "0.00",
                                texto: $pagadoTexto,
                                teclado: .decimalPad
                            )
                        }
                    }
                    .tarjeta()

                    // Resumen de cómo queda la cuenta (solo en abonos)
                    if tipo == .abono {
                        VStack(alignment: .leading, spacing: 10) {
                            TituloSeccion(texto: "Así queda la cuenta", icono: "equal.circle.fill")
                            FilaDato(icono: "arrow.left.circle", titulo: "Saldo actual", valor: Formato.dinero(paciente.saldo))
                            FilaDato(icono: "minus.circle", titulo: "Pago", valor: Formato.dinero(pagado))
                            Divider()
                            HStack {
                                Text(saldoDespues > 0.009 ? "Quedará a deber" : (saldoDespues < -0.009 ? "Saldo a favor" : "Queda al corriente"))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.blueLagoon)
                                Spacer()
                                Text(Formato.dinero(abs(saldoDespues)))
                                    .font(.title3.bold())
                                    .foregroundStyle(saldoDespues > 0.009 ? Color.sapphire : Color.scooter)
                            }
                        }
                        .tarjeta()
                    }

                    // Próxima cita (solo en consultas)
                    if tipo == .consulta {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Agendar próxima cita", isOn: $agendarCita)
                                .foregroundStyle(Color.sapphire)
                                .tint(Color.scooter)
                            if agendarCita {
                                DatePicker(
                                    "Fecha y hora",
                                    selection: $fechaCita,
                                    in: Date.now...,
                                    displayedComponents: [.date, .hourAndMinute]
                                )
                                .foregroundStyle(Color.sapphire)
                            }
                        }
                        .tarjeta()
                    }

                    if !mensajeError.isEmpty {
                        Text(mensajeError)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.sapphire)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color.heather.opacity(0.6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    BotonPrincipal(
                        titulo: tipo == .consulta ? "Registrar consulta" : "Registrar abono",
                        icono: "checkmark.circle.fill"
                    ) {
                        guardar()
                    }
                }
                .padding()
            }
            .fondoPantalla()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Registrar pago")
            .navigationBarTitleDisplayMode(.inline)
            .estiloBarraNavegacion()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }

    // MARK: - Guardar

    func guardar() {
        if tipo == .consulta && costo <= 0 {
            mensajeError = "Escribe el costo de la consulta."
            return
        }
        if tipo == .abono && pagado <= 0 {
            mensajeError = "Escribe el monto del abono."
            return
        }

        let conceptoLimpio = concepto.trimmingCharacters(in: .whitespacesAndNewlines)
        let nuevo = Movimiento(
            fecha: tipo == .consulta ? .now : fecha,
            tipo: tipo.rawValue,
            concepto: conceptoLimpio.isEmpty ? (tipo == .consulta ? "Consulta" : "Abono") : conceptoLimpio,
            costo: costo,
            pagado: pagado
        )
        context.insert(nuevo)
        paciente.movimientos.append(nuevo)

        if tipo == .consulta && agendarCita {
            paciente.tieneProximaCita = true
            paciente.proximaCita = fechaCita
        }
        dismiss()
    }
}

#Preview {
    MovimientoFormView(paciente: DatosEjemplo.pacienteEjemplo)
        .modelContainer(DatosEjemplo.contenedorPreview)
}
