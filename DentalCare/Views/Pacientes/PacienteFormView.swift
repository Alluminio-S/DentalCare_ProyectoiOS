//
//  PacienteFormView.swift
//  DentalCare
//
//  Hoja modal para AGREGAR un paciente nuevo o EDITAR uno existente.
//  - PacienteFormView()                  -> paciente nuevo
//  - PacienteFormView(paciente: alguien) -> editar
//

import SwiftUI
import SwiftData

struct PacienteFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var paciente: Paciente?

    // Variables de estado de cada control
    @State private var nombre: String
    @State private var telefono: String
    @State private var fechaNacimiento: Date
    @State private var fechaInicio: Date
    @State private var tipoTratamiento: String
    @State private var tieneProximaCita: Bool
    @State private var proximaCita: Date
    @State private var notas: String

    // Solo para paciente nuevo: primer cobro
    @State private var concepto = "Colocación de brackets"
    @State private var costoTexto = ""
    @State private var pagadoTexto = ""

    @State private var mensajeError = ""

    private var esNuevo: Bool { paciente == nil }

    init(paciente: Paciente? = nil) {
        self.paciente = paciente
        let haceQuinceAnios = Calendar.current.date(byAdding: .year, value: -15, to: .now) ?? .now

        _nombre = State(initialValue: paciente?.nombreCompleto ?? "")
        _telefono = State(initialValue: paciente?.telefono ?? "")
        _fechaNacimiento = State(initialValue: paciente?.fechaNacimiento ?? haceQuinceAnios)
        _fechaInicio = State(initialValue: paciente?.fechaInicio ?? .now)
        _tipoTratamiento = State(initialValue: paciente?.tipoTratamiento ?? Paciente.tiposTratamiento[0])
        _tieneProximaCita = State(initialValue: paciente?.tieneProximaCita ?? true)
        _proximaCita = State(initialValue: paciente?.proximaCita ?? Formato.sugerenciaCita())
        _notas = State(initialValue: paciente?.notas ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Datos personales
                    VStack(alignment: .leading, spacing: 14) {
                        TituloSeccion(texto: "Datos del paciente", icono: "person.fill")

                        CampoTexto(
                            titulo: "Nombre completo",
                            icono: "person.text.rectangle",
                            placeholder: "Ej. Ana Sofía Ramírez López",
                            texto: $nombre,
                            capitalizacion: .words
                        )

                        CampoTexto(
                            titulo: "Teléfono (opcional)",
                            icono: "phone.fill",
                            placeholder: "Ej. 477 123 4567",
                            texto: $telefono,
                            teclado: .phonePad
                        )

                        DatePicker(
                            "Fecha de nacimiento",
                            selection: $fechaNacimiento,
                            in: ...Date.now,
                            displayedComponents: .date
                        )
                        .foregroundStyle(Color.sapphire)
                    }
                    .tarjeta()

                    // Tratamiento
                    VStack(alignment: .leading, spacing: 14) {
                        TituloSeccion(texto: "Tratamiento", icono: "mouth.fill")

                        DatePicker(
                            "Inicio del tratamiento",
                            selection: $fechaInicio,
                            displayedComponents: .date
                        )
                        .foregroundStyle(Color.sapphire)

                        HStack {
                            Text("Tipo")
                                .foregroundStyle(Color.sapphire)
                            Spacer()
                            Picker("Tipo de tratamiento", selection: $tipoTratamiento) {
                                ForEach(Paciente.tiposTratamiento, id: \.self) { tipo in
                                    Text(tipo).tag(tipo)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(Color.scooter)
                        }

                        Divider()

                        Toggle("Agendar próxima cita", isOn: $tieneProximaCita)
                            .foregroundStyle(Color.sapphire)
                            .tint(Color.scooter)

                        if tieneProximaCita {
                            DatePicker(
                                "Fecha y hora",
                                selection: $proximaCita,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .foregroundStyle(Color.sapphire)
                        }
                    }
                    .tarjeta()

                    // Primer cobro (solo al registrar)
                    if esNuevo {
                        VStack(alignment: .leading, spacing: 14) {
                            TituloSeccion(texto: "Primer cobro (opcional)", icono: "dollarsign.circle.fill")
                            Text("Si el paciente ya debía algo de antes, puedes registrarlo aquí como \"Adeudo anterior\".")
                                .font(.caption)
                                .foregroundStyle(Color.blueLagoon)

                            CampoTexto(titulo: "Concepto", icono: "text.alignleft", placeholder: "Ej. Colocación de brackets", texto: $concepto)

                            HStack(spacing: 12) {
                                CampoTexto(titulo: "Costo", icono: "dollarsign", placeholder: "0", texto: $costoTexto, teclado: .decimalPad)
                                CampoTexto(titulo: "Pagó", icono: "banknote", placeholder: "0", texto: $pagadoTexto, teclado: .decimalPad)
                            }

                            let resta = Formato.numero(costoTexto) - Formato.numero(pagadoTexto)
                            if resta > 0 {
                                Text("Quedará a deber \(Formato.dinero(resta))")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.sapphire)
                            }
                        }
                        .tarjeta()
                    }

                    // Notas
                    VStack(alignment: .leading, spacing: 14) {
                        CampoTexto(
                            titulo: "Notas (opcional)",
                            icono: "note.text",
                            placeholder: "Alergias, quién paga, observaciones...",
                            texto: $notas,
                            multilinea: true
                        )
                    }
                    .tarjeta()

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
                        titulo: esNuevo ? "Registrar paciente" : "Guardar cambios",
                        icono: "checkmark.circle.fill"
                    ) {
                        guardar()
                    }
                }
                .padding()
            }
            .fondoPantalla()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(esNuevo ? "Nuevo paciente" : "Editar paciente")
            .navigationBarTitleDisplayMode(.inline)
            .estiloBarraNavegacion()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }

    // MARK: - Lógica para guardar en la base de datos

    func guardar() {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else {
            mensajeError = "Escribe el nombre completo del paciente."
            return
        }

        if let paciente {
            // Editar
            paciente.nombreCompleto = nombreLimpio
            paciente.telefono = telefono
            paciente.fechaNacimiento = fechaNacimiento
            paciente.fechaInicio = fechaInicio
            paciente.tipoTratamiento = tipoTratamiento
            paciente.tieneProximaCita = tieneProximaCita
            paciente.proximaCita = proximaCita
            paciente.notas = notas
        } else {
            // Nuevo
            let nuevo = Paciente(
                nombreCompleto: nombreLimpio,
                fechaNacimiento: fechaNacimiento,
                fechaInicio: fechaInicio,
                telefono: telefono,
                tipoTratamiento: tipoTratamiento,
                tieneProximaCita: tieneProximaCita,
                proximaCita: proximaCita,
                notas: notas
            )
            context.insert(nuevo)

            let costo = Formato.numero(costoTexto)
            let pagado = Formato.numero(pagadoTexto)
            if costo > 0 || pagado > 0 {
                let primerCobro = Movimiento(
                    fecha: fechaInicio,
                    tipo: TipoMovimiento.consulta.rawValue,
                    concepto: concepto.isEmpty ? "Consulta inicial" : concepto,
                    costo: costo,
                    pagado: pagado
                )
                context.insert(primerCobro)
                nuevo.movimientos.append(primerCobro)
            }
        }
        dismiss()
    }
}

#Preview {
    PacienteFormView()
        .modelContainer(DatosEjemplo.contenedorPreview)
}
