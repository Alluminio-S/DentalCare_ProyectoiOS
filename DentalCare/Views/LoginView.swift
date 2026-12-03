//
//  LoginView.swift
//  DentalCare
//
//  Inicio de sesión simple: solo una contraseña (1234).
//  La app es para una sola persona, por eso no hay registro.
//

import SwiftUI

struct LoginView: View {
    @State private var contrasenia: String = ""
    @State private var sesionIniciada: Bool = false
    @State private var mostrarError: Bool = false

    var body: some View {
        if sesionIniciada {
            HomeView(sesionIniciada: $sesionIniciada)
        } else {
            ZStack {
                LinearGradient(
                    colors: [.sapphire, .blueLagoon],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 28) {
                    Spacer()

                    // Logo
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .padding(26)
                        .frame(width: 150, height: 150)
                        .background(Color.alabaster)
                        .clipShape(Circle())
                        .shadow(color: Color.sapphire.opacity(0.4), radius: 16, y: 8)

                    VStack(spacing: 8) {
                        Text("Bienvenida, doctora Martha")
                            .font(.largeTitle)
                            .bold()
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.alabaster)

                        Text("DentalCare · Registro de pacientes de ortodoncia")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.alabaster.opacity(0.8))
                    }

                    // Tarjeta con la contraseña
                    VStack(spacing: 16) {
                        CampoTexto(
                            titulo: "Contraseña",
                            icono: "lock.fill",
                            placeholder: "Ingresa tu contraseña",
                            texto: $contrasenia,
                            esSeguro: true
                        )
                        .onSubmit { validarContrasenia() }

                        if mostrarError {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text("Contraseña incorrecta, intenta de nuevo")
                            }
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.sapphire)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(Color.heather.opacity(0.6))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        BotonPrincipal(titulo: "Entrar", icono: "arrow.right.circle.fill") {
                            validarContrasenia()
                        }
                    }
                    .tarjeta()
                    .padding(.horizontal, 24)

                    Spacer()
                    Spacer()
                }
            }
            .animation(.easeInOut, value: mostrarError)
        }
    }

    func validarContrasenia() {
        if contrasenia == "1234" {
            mostrarError = false
            contrasenia = ""
            withAnimation {
                sesionIniciada = true
            }
        } else {
            mostrarError = true
        }
    }
}

#Preview {
    LoginView()
        .modelContainer(DatosEjemplo.contenedorPreview)
}
