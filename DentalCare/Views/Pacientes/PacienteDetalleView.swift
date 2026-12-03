//
//  PacienteDetalleView.swift
//  DentalCare
//
//  Expediente del paciente (pantalla de detalle).
//  Desde aquí se navega al historial de pagos y a la galería de fotos,
//  y se abren hojas modales para registrar consultas, abonos y citas.
//

import SwiftUI
import SwiftData

struct PacienteDetalleView: View {
    @Bindable var paciente: Paciente

    @State private var mostrarEditar = false
    @State private var mostrarCita = false
    @State private var movimientoNuevo: TipoMovimiento?   // Consulta o abono a registrar

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                encabezado
                datosGenerales
                tarjetaCita
                tarjetaSaldo
                tarjetaHistorial
                tarjetaFotos
                tarjetaTratamiento
            }
            .padding()
        }
        .fondoPantalla()
        .navigationTitle("Expediente")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .estiloBarraNavegacion()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    mostrarEditar = true
                } label: {
                    Label("Editar", systemImage: "pencil")
                }
            }
        }
        // Hojas modales
        .sheet(isPresented: $mostrarEditar) {
            PacienteFormView(paciente: paciente)
        }
        .sheet(isPresented: $mostrarCita) {
            ProximaCitaView(paciente: paciente)
        }
        .sheet(item: $movimientoNuevo) { tipo in
            MovimientoFormView(paciente: paciente, tipoInicial: tipo)
        }
    }

    // MARK: - Secciones

    private var encabezado: some View {
        VStack(spacing: 10) {
            AvatarIniciales(iniciales: paciente.iniciales, tamano: 84, conBorde: true)

            Text(paciente.nombreCompleto)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.alabaster)

            Text("\(paciente.edad) años · \(paciente.tipoTratamiento)")
                .font(.subheadline)
                .foregroundStyle(Color.alabaster.opacity(0.85))

            EtiquetaEstado(
                texto: paciente.tratamientoActivo ? "En tratamiento" : "Tratamiento finalizado",
                icono: paciente.tratamientoActivo ? "sparkles" : "flag.checkered",
                estilo: .neutro
            )
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            LinearGradient(colors: [.sapphire, .blueLagoon], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var datosGenerales: some View {
        VStack(alignment: .leading, spacing: 14) {
            TituloSeccion(texto: "Datos generales", icono: "person.text.rectangle")
            FilaDato(icono: "birthday.cake.fill", titulo: "Nacimiento", valor: Formato.fecha(paciente.fechaNacimiento))
            Divider()
            FilaDato(icono: "play.circle.fill", titulo: "Inicio de tratamiento", valor: Formato.fecha(paciente.fechaInicio))
            Divider()
            FilaDato(icono: "hourglass", titulo: "Tiempo en tratamiento", valor: Formato.duracion(desde: paciente.fechaInicio))

            if !paciente.telefono.isEmpty {
                Divider()
                HStack {
                    FilaDato(icono: "phone.fill", titulo: "Teléfono", valor: paciente.telefono)
                    if let url = URL(string: "tel:\(paciente.telefono.filter { $0.isNumber })") {
                        Link(destination: url) {
                            Image(systemName: "phone.arrow.up.right.fill")
                                .foregroundStyle(Color.alabaster)
                                .frame(width: 34, height: 34)
                                .background(Color.scooter)
                                .clipShape(Circle())
                        }
                    }
                }
            }
        }
        .tarjeta()
    }

    private var tarjetaCita: some View {
        HStack(spacing: 14) {
            Image(systemName: paciente.citaVencida ? "exclamationmark.triangle.fill" : "calendar.badge.clock")
                .font(.title2)
                .foregroundStyle(Color.alabaster)
                .frame(width: 52, height: 52)
                .background(paciente.tieneProximaCita && !paciente.citaVencida ? Color.scooter : Color.sapphire)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 3) {
                Text("Próxima cita")
                    .font(.caption)
                    .foregroundStyle(Color.blueLagoon)
                Text(paciente.tieneProximaCita ? Formato.cita(paciente.proximaCita) : "Sin cita agendada")
                    .font(.headline)
                    .foregroundStyle(Color.sapphire)
                if paciente.citaVencida {
                    Text("La fecha ya pasó, agenda una nueva cita")
                        .font(.caption)
                        .foregroundStyle(Color.sapphire)
                }
            }

            Spacer()

            Button {
                mostrarCita = true
            } label: {
                Text(paciente.tieneProximaCita ? "Cambiar" : "Agendar")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.alabaster)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.scooter)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .tarjeta()
    }

    private var tarjetaSaldo: some View {
        VStack(alignment: .leading, spacing: 14) {
            TituloSeccion(texto: "Estado de cuenta", icono: "creditcard.fill")

            HStack {
                columnaDinero(titulo: "Total consultas", valor: paciente.totalCobrado)
                Spacer()
                columnaDinero(titulo: "Total pagado", valor: paciente.totalPagado)
            }

            Divider()

            HStack {
                Text(textoSaldo)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.blueLagoon)
                Spacer()
                Text(Formato.dinero(abs(paciente.saldo)))
                    .font(.title2.bold())
                    .foregroundStyle(paciente.tieneAdeudo ? Color.sapphire : Color.scooter)
            }
            .padding(12)
            .background(paciente.tieneAdeudo ? Color.heather.opacity(0.45) : Color.scooter.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            HStack(spacing: 12) {
                BotonPrincipal(titulo: "Consulta", icono: "stethoscope") {
                    movimientoNuevo = .consulta
                }
                BotonPrincipal(titulo: "Abono", icono: "banknote", estilo: .contorno) {
                    movimientoNuevo = .abono
                }
            }
        }
        .tarjeta()
    }

    private var tarjetaHistorial: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                TituloSeccion(texto: "Consultas y pagos", icono: "list.bullet.rectangle")
                NavigationLink {
                    HistorialPagosView(paciente: paciente)
                } label: {
                    Text("Ver todo")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.scooter)
                }
            }

            if paciente.movimientos.isEmpty {
                Text("Todavía no hay consultas ni pagos registrados.")
                    .font(.subheadline)
                    .foregroundStyle(Color.blueLagoon)
            } else {
                ForEach(paciente.movimientosOrdenados.prefix(3)) { movimiento in
                    FilaMovimientoView(movimiento: movimiento)
                }
            }
        }
        .tarjeta()
    }

    private var tarjetaFotos: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                TituloSeccion(texto: "Fotos de progreso (\(paciente.fotos.count))", icono: "photo.on.rectangle.angled")
                NavigationLink {
                    GaleriaFotosView(paciente: paciente)
                } label: {
                    Text(paciente.fotos.isEmpty ? "Agregar" : "Ver galería")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.scooter)
                }
            }

            if paciente.fotos.isEmpty {
                Text("Agrega fotos para ver el avance del tratamiento.")
                    .font(.subheadline)
                    .foregroundStyle(Color.blueLagoon)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(paciente.fotosOrdenadas.suffix(8)) { foto in
                            NavigationLink {
                                FotoDetalleView(foto: foto)
                            } label: {
                                VStack(spacing: 4) {
                                    FotoMiniatura(foto: foto)
                                        .frame(width: 90)
                                    Text(Formato.fecha(foto.fecha))
                                        .font(.caption2)
                                        .foregroundStyle(Color.blueLagoon)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .tarjeta()
    }

    private var tarjetaTratamiento: some View {
        VStack(alignment: .leading, spacing: 12) {
            TituloSeccion(texto: "Tratamiento", icono: "mouth.fill")

            Toggle(isOn: $paciente.tratamientoActivo) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tratamiento activo")
                        .foregroundStyle(Color.sapphire)
                    Text("Desactívalo cuando el paciente termine su ortodoncia")
                        .font(.caption)
                        .foregroundStyle(Color.blueLagoon)
                }
            }
            .tint(Color.scooter)

            if !paciente.notas.isEmpty {
                Divider()
                Text("Notas")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.blueLagoon)
                Text(paciente.notas)
                    .font(.subheadline)
                    .foregroundStyle(Color.sapphire)
            }
        }
        .tarjeta()
    }

    // MARK: - Ayudantes

    private var textoSaldo: String {
        if paciente.tieneAdeudo {
            return "Saldo pendiente"
        } else if paciente.saldo < -0.009 {
            return "Saldo a favor"
        } else {
            return "Sin adeudo"
        }
    }

    private func columnaDinero(titulo: String, valor: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titulo)
                .font(.caption)
                .foregroundStyle(Color.blueLagoon)
            Text(Formato.dinero(valor))
                .font(.headline)
                .foregroundStyle(Color.sapphire)
        }
    }
}

#Preview {
    NavigationStack {
        PacienteDetalleView(paciente: DatosEjemplo.pacienteEjemplo)
    }
    .modelContainer(DatosEjemplo.contenedorPreview)
}
