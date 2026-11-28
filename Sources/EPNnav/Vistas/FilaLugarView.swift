import SwiftUI

/// Fila de la lista: icono, nombre, facultad y ubicación (edificio y piso).
struct FilaLugarView: View {
    let lugar: LugarEPN
    /// Pista de accesibilidad según el rol que la muestra.
    var pista: String = "Toca para ver el detalle."

    private var colorIcono: Color {
        lugar.esLaboratorio ? .indigo : .teal
    }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: lugar.simbolo)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(colorIcono.gradient)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(lugar.nombre)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(lugar.facultad)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(lugar.ubicacion)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            Text(lugar.etiqueta)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(Color(.tertiarySystemFill))
                )
                .lineLimit(1)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        )
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint(pista)
    }
}
