import SwiftUI

/// Tarjeta inferior con el destino, la distancia y el botón de navegación.
///
/// Es la pieza que en el mockup aparece sobre el mapa cuando el usuario elige
/// un lugar: resumen de la ruta y acción principal «Iniciar navegación».
struct TarjetaRutaView: View {
    let lugar: LugarEPN
    let metros: Int
    let minutos: Int
    let guardado: Bool
    let onGuardar: () -> Void
    let onCerrar: () -> Void
    let onIniciar: () -> Void

    var body: some View {
        VStack(spacing: 11) {
            encabezado
            Divider()
            metricas
            botonIniciar
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.white.opacity(0.15), lineWidth: 0.5)
        )
    }

    // MARK: Encabezado

    private var encabezado: some View {
        HStack(spacing: 12) {
            Image(systemName: lugar.simbolo)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill((lugar.esLaboratorio ? Color.indigo : Color.teal).gradient)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(lugar.nombre)
                    .font(.subheadline.weight(.bold))
                    .lineLimit(1)

                Text(lugar.facultad)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text("\(lugar.edificio.id) · \(lugar.piso)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button(action: onGuardar) {
                Image(systemName: guardado ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(guardado ? Color.accentColor : Color.secondary)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color(.tertiarySystemFill)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(guardado ? "Quitar de guardados" : "Guardar lugar")

            Button(action: onCerrar) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color(.tertiarySystemFill)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cerrar ruta")
        }
    }

    // MARK: Métricas

    private var metricas: some View {
        HStack(spacing: 16) {
            Label {
                Text("\(minutos) min")
                    .font(.subheadline.weight(.bold))
            } icon: {
                Image(systemName: "figure.walk")
                    .foregroundStyle(.tint)
            }

            Label {
                Text("\(metros) m")
                    .font(.subheadline.weight(.semibold))
            } icon: {
                Image(systemName: "ruler")
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            Text("Ruta de ejemplo")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }

    // MARK: Acción principal

    private var botonIniciar: some View {
        Button(action: onIniciar) {
            HStack(spacing: 8) {
                Image(systemName: "location.north.fill")
                    .font(.system(size: 15, weight: .bold))
                Text("Iniciar navegación")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.accentColor.gradient)
            )
        }
        .buttonStyle(.plain)
        .accessibilityHint("Abre las indicaciones paso a paso.")
    }
}
