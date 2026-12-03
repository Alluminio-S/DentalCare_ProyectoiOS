//
//  GaleriaFotosView.swift
//  DentalCare
//
//  Fotos de progreso del paciente, de la más antigua a la más reciente.
//  Mantén presionada una foto para eliminarla.
//

import SwiftUI
import SwiftData
import PhotosUI

struct GaleriaFotosView: View {
    @Environment(\.modelContext) private var context

    let paciente: Paciente

    @State private var fotosSeleccionadas: [PhotosPickerItem] = []
    @State private var cargando = false

    private var columnas: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PhotosPicker(selection: $fotosSeleccionadas, maxSelectionCount: 10, matching: .images) {
                    HStack(spacing: 8) {
                        Image(systemName: "photo.badge.plus")
                        Text("Agregar fotos desde la galería")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Color.alabaster)
                    .background(Color.scooter)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                if cargando {
                    HStack {
                        ProgressView()
                            .tint(Color.scooter)
                        Text("Guardando fotos...")
                            .foregroundStyle(Color.blueLagoon)
                    }
                }

                if paciente.fotos.isEmpty {
                    EstadoVacio(
                        icono: "photo.on.rectangle.angled",
                        titulo: "Sin fotos todavía",
                        mensaje: "Toma las fotos con la cámara del iPhone y agrégalas aquí para comparar el avance."
                    )
                    .tarjeta()
                } else {
                    LazyVGrid(columns: columnas, spacing: 10) {
                        ForEach(paciente.fotosOrdenadas) { foto in
                            NavigationLink {
                                FotoDetalleView(foto: foto)
                            } label: {
                                VStack(spacing: 4) {
                                    FotoMiniatura(foto: foto)
                                    Text(Formato.fecha(foto.fecha))
                                        .font(.caption2)
                                        .foregroundStyle(Color.blueLagoon)
                                }
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    eliminar(foto)
                                } label: {
                                    Label("Eliminar foto", systemImage: "trash")
                                }
                            }
                        }
                    }

                    Text("Mantén presionada una foto para eliminarla.")
                        .font(.caption)
                        .foregroundStyle(Color.blueLagoon)
                }
            }
            .padding()
        }
        .fondoPantalla()
        .navigationTitle("Fotos de progreso")
        .navigationBarTitleDisplayMode(.inline)
        .estiloBarraNavegacion()
        .onChange(of: fotosSeleccionadas) { _, nuevas in
            guard !nuevas.isEmpty else { return }
            Task {
                cargando = true
                for item in nuevas {
                    if let datos = try? await item.loadTransferable(type: Data.self) {
                        guardarFoto(datos)
                    }
                }
                fotosSeleccionadas = []
                cargando = false
            }
        }
    }

    func guardarFoto(_ datos: Data) {
        let foto = FotoProgreso(fecha: .now, imagen: FotoProgreso.reducir(datos))
        context.insert(foto)
        paciente.fotos.append(foto)
    }

    func eliminar(_ foto: FotoProgreso) {
        paciente.fotos.removeAll { $0.persistentModelID == foto.persistentModelID }
        context.delete(foto)
    }
}

#Preview {
    NavigationStack {
        GaleriaFotosView(paciente: DatosEjemplo.pacienteEjemplo)
    }
    .modelContainer(DatosEjemplo.contenedorPreview)
}
