//
//  PacientesView.swift
//  DentalCare
//
//  Lista principal de pacientes con buscador y filtros.
//  Desde aquí se abre el expediente (detalle) y el formulario modal
//  para agregar un paciente nuevo.
//

import SwiftUI
import SwiftData

/// Opciones del Picker de filtro
enum FiltroPacientes: String, CaseIterable, Identifiable {
    case todos = "Todos"
    case activos = "Activos"
    case adeudo = "Con adeudo"
    case finalizados = "Finalizados"

    var id: String { rawValue }
}

struct PacientesView: View {
    @Environment(\.modelContext) private var context

    @Query(sort: \Paciente.nombreCompleto) private var pacientes: [Paciente]

    @State private var busqueda = ""
    @State private var filtro: FiltroPacientes = .todos
    @State private var mostrarNuevoPaciente = false
    @State private var pacienteAEliminar: Paciente?
    @State private var confirmarEliminar = false

    /// Pacientes después de aplicar el buscador y el filtro
    private var pacientesFiltrados: [Paciente] {
        pacientes.filter { paciente in
            let coincideBusqueda = busqueda.isEmpty
                || paciente.nombreCompleto.localizedStandardContains(busqueda)

            let coincideFiltro: Bool
            switch filtro {
            case .todos: coincideFiltro = true
            case .activos: coincideFiltro = paciente.tratamientoActivo
            case .adeudo: coincideFiltro = paciente.tieneAdeudo
            case .finalizados: coincideFiltro = !paciente.tratamientoActivo
            }
            return coincideBusqueda && coincideFiltro
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                EncabezadoView(
                    titulo: "Pacientes",
                    subtitulo: "\(pacientes.count) expedientes registrados",
                    icono: "plus"
                ) {
                    mostrarNuevoPaciente = true
                }

                // Buscador y filtro
                VStack(spacing: 12) {
                    CampoTexto(
                        icono: "magnifyingglass",
                        placeholder: "Buscar por nombre...",
                        texto: $busqueda,
                        capitalizacion: .words
                    )

                    Picker("Filtro", selection: $filtro) {
                        ForEach(FiltroPacientes.allCases) { opcion in
                            Text(opcion.rawValue).tag(opcion)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding([.horizontal, .top])

                if pacientes.isEmpty {
                    listaVacia
                } else {
                    List {
                        ForEach(pacientesFiltrados) { paciente in
                            // El NavigationLink va oculto detrás de la tarjeta
                            // para que no aparezca la flecha extra de la lista.
                            ZStack {
                                NavigationLink {
                                    PacienteDetalleView(paciente: paciente)
                                } label: {
                                    EmptyView()
                                }
                                .opacity(0)

                                PacienteCardView(paciente: paciente)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    pacienteAEliminar = paciente
                                    confirmarEliminar = true
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                            }
                        }

                        if pacientesFiltrados.isEmpty {
                            EstadoVacio(
                                icono: "magnifyingglass",
                                titulo: "Sin resultados",
                                mensaje: "No hay pacientes que coincidan con la búsqueda."
                            )
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .fondoPantalla()
            .toolbar(.hidden, for: .navigationBar)
            // Flujo modal para agregar un paciente
            .sheet(isPresented: $mostrarNuevoPaciente) {
                PacienteFormView()
            }
            .alert("¿Eliminar paciente?", isPresented: $confirmarEliminar, presenting: pacienteAEliminar) { paciente in
                Button("Cancelar", role: .cancel) { }
                Button("Eliminar", role: .destructive) {
                    pacienteAEliminar = nil
                    context.delete(paciente)
                }
            } message: { paciente in
                Text("Se borrará el expediente de \(paciente.nombreCompleto) con todos sus pagos y fotos. Esta acción no se puede deshacer.")
            }
        }
    }

    /// Lo que se ve cuando aún no hay ningún paciente
    private var listaVacia: some View {
        VStack(spacing: 16) {
            Spacer()
            EstadoVacio(
                icono: "person.crop.circle.badge.plus",
                titulo: "Aún no hay pacientes",
                mensaje: "Agrega tu primer paciente con el botón +"
            )
            BotonPrincipal(titulo: "Agregar paciente", icono: "plus") {
                mostrarNuevoPaciente = true
            }
            BotonPrincipal(titulo: "Cargar pacientes de ejemplo", icono: "tray.and.arrow.down", estilo: .contorno) {
                DatosEjemplo.cargar(en: context)
            }
            Spacer()
        }
        .padding(24)
    }
}

#Preview {
    PacientesView()
        .modelContainer(DatosEjemplo.contenedorPreview)
}
