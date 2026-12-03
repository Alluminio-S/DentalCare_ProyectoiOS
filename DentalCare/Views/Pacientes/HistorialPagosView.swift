//
//  HistorialPagosView.swift
//  DentalCare
//
//  Lista completa de consultas y abonos de un paciente.
//  Desliza un renglón a la izquierda para borrarlo.
//

import SwiftUI
import SwiftData

struct HistorialPagosView: View {
    @Environment(\.modelContext) private var context

    let paciente: Paciente

    @State private var mostrarNuevo = false

    var body: some View {
        List {
            // Resumen
            Section {
                FilaDato(icono: "stethoscope", titulo: "Total consultas", valor: Formato.dinero(paciente.totalCobrado))
                FilaDato(icono: "banknote", titulo: "Total pagado", valor: Formato.dinero(paciente.totalPagado))
                FilaDato(
                    icono: paciente.tieneAdeudo ? "exclamationmark.circle.fill" : "checkmark.circle.fill",
                    titulo: paciente.tieneAdeudo ? "Debe" : "Saldo",
                    valor: Formato.dinero(paciente.saldo)
                )
            } header: {
                Text(paciente.nombreCompleto)
                    .foregroundStyle(Color.blueLagoon)
            }
            .listRowBackground(Color.alabaster)

            // Movimientos
            Section {
                if paciente.movimientos.isEmpty {
                    EstadoVacio(icono: "tray", titulo: "Sin movimientos", mensaje: "Registra la primera consulta o abono con el botón +")
                } else {
                    ForEach(paciente.movimientosOrdenados) { movimiento in
                        FilaMovimientoView(movimiento: movimiento)
                    }
                    .onDelete(perform: eliminar)
                }
            } header: {
                Text("Consultas y abonos")
                    .foregroundStyle(Color.blueLagoon)
            } footer: {
                Text("Desliza un movimiento hacia la izquierda para eliminarlo.")
                    .foregroundStyle(Color.blueLagoon)
            }
            .listRowBackground(Color.alabaster)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .fondoPantalla()
        .navigationTitle("Historial de pagos")
        .navigationBarTitleDisplayMode(.inline)
        .estiloBarraNavegacion()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    mostrarNuevo = true
                } label: {
                    Label("Agregar", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $mostrarNuevo) {
            MovimientoFormView(paciente: paciente)
        }
    }

    func eliminar(_ posiciones: IndexSet) {
        let ordenados = paciente.movimientosOrdenados
        for indice in posiciones {
            let movimiento = ordenados[indice]
            paciente.movimientos.removeAll { $0.persistentModelID == movimiento.persistentModelID }
            context.delete(movimiento)
        }
    }
}

#Preview {
    NavigationStack {
        HistorialPagosView(paciente: DatosEjemplo.pacienteEjemplo)
    }
    .modelContainer(DatosEjemplo.contenedorPreview)
}
