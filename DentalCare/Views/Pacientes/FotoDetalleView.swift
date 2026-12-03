//
//  FotoDetalleView.swift
//  DentalCare
//
//  Foto en grande con su fecha y una nota editable.
//

import SwiftUI
import SwiftData

struct FotoDetalleView: View {
    @Bindable var foto: FotoProgreso

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let imagen = UIImage(data: foto.imagen) {
                    Image(uiImage: imagen)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .shadow(color: Color.sapphire.opacity(0.15), radius: 10, y: 6)
                }

                VStack(alignment: .leading, spacing: 14) {
                    DatePicker("Fecha de la foto", selection: $foto.fecha, displayedComponents: .date)
                        .foregroundStyle(Color.sapphire)

                    if let paciente = foto.paciente {
                        FilaDato(
                            icono: "hourglass",
                            titulo: "Tiempo de tratamiento",
                            valor: Formato.duracion(desde: paciente.fechaInicio, hasta: foto.fecha)
                        )
                    }

                    CampoTexto(
                        titulo: "Nota",
                        icono: "note.text",
                        placeholder: "Ej. Cambio de arco, cierre de espacios...",
                        texto: $foto.nota,
                        multilinea: true
                    )
                }
                .tarjeta()
            }
            .padding()
        }
        .fondoPantalla()
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(Formato.fecha(foto.fecha))
        .navigationBarTitleDisplayMode(.inline)
        .estiloBarraNavegacion()
    }
}
