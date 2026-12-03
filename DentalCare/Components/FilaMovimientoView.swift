//
//  FilaMovimientoView.swift
//  DentalCare
//
//  COMPONENTE REUTILIZABLE: renglón de una consulta o un abono
//  en el historial de pagos.
//

import SwiftUI

struct FilaMovimientoView: View {
    var movimiento: Movimiento

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: movimiento.esAbono ? "banknote" : "stethoscope")
                .foregroundStyle(movimiento.esAbono ? Color.scooter : Color.alabaster)
                .frame(width: 38, height: 38)
                .background(movimiento.esAbono ? Color.scooter.opacity(0.15) : Color.blueLagoon)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(movimiento.concepto.isEmpty ? movimiento.tipo : movimiento.concepto)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.sapphire)
                Text(Formato.fecha(movimiento.fecha))
                    .font(.caption)
                    .foregroundStyle(Color.blueLagoon)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if movimiento.esAbono {
                    Text("+ \(Formato.dinero(movimiento.pagado))")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.scooter)
                    Text("Abono")
                        .font(.caption)
                        .foregroundStyle(Color.blueLagoon)
                } else {
                    Text("Costo \(Formato.dinero(movimiento.costo))")
                        .font(.caption)
                        .foregroundStyle(Color.blueLagoon)
                    Text("Pagó \(Formato.dinero(movimiento.pagado))")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.sapphire)
                    if movimiento.quedoADeber > 0 {
                        Text("Quedó a deber \(Formato.dinero(movimiento.quedoADeber))")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.sapphire)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.heather.opacity(0.6))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    VStack {
        FilaMovimientoView(movimiento: Movimiento(tipo: "Consulta", concepto: "Ajuste mensual", costo: 600, pagado: 300))
        FilaMovimientoView(movimiento: Movimiento(tipo: "Abono", concepto: "Abono", costo: 0, pagado: 500))
    }
    .padding()
    .modelContainer(DatosEjemplo.contenedorPreview)
}
