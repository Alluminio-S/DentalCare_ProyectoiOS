//
//  CampoTexto.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: campo de entrada estilizado con título e ícono.
//  Sirve para texto normal, números, contraseñas y notas de varias líneas.
//

import SwiftUI

struct CampoTexto: View {
    var titulo: String = ""
    var icono: String
    var placeholder: String
    @Binding var texto: String
    var teclado: UIKeyboardType = .default
    var capitalizacion: TextInputAutocapitalization = .sentences
    var esSeguro: Bool = false
    var multilinea: Bool = false

    @State private var mostrarTexto = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !titulo.isEmpty {
                Text(titulo)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.blueLagoon)
            }

            HStack(alignment: multilinea ? .top : .center, spacing: 10) {
                Image(systemName: icono)
                    .foregroundStyle(Color.scooter)
                    .frame(width: 22)

                if esSeguro && !mostrarTexto {
                    SecureField(placeholder, text: $texto)
                } else if multilinea {
                    TextField(placeholder, text: $texto, axis: .vertical)
                        .lineLimit(3...6)
                } else {
                    TextField(placeholder, text: $texto)
                        .keyboardType(teclado)
                        .textInputAutocapitalization(capitalizacion)
                }

                // Botón de ojo para ver/ocultar la contraseña
                if esSeguro {
                    Button {
                        mostrarTexto.toggle()
                    } label: {
                        Image(systemName: mostrarTexto ? "eye.slash" : "eye")
                            .foregroundStyle(Color.blueLagoon)
                    }
                }
            }
            .foregroundStyle(Color.sapphire)
            .padding(14)
            .background(Color.alabaster)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.heather, lineWidth: 1)
            )
        }
    }
}

#Preview {
    @Previewable @State var texto = ""
    VStack(spacing: 16) {
        CampoTexto(titulo: "Nombre completo", icono: "person.fill", placeholder: "Ej. Ana López", texto: $texto)
        CampoTexto(titulo: "Contraseña", icono: "lock.fill", placeholder: "••••", texto: $texto, esSeguro: true)
    }
    .padding()
}
