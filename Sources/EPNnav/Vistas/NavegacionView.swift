import SwiftUI

/// Navegación paso a paso hacia el destino.
///
/// Es una simulación: la ruta viene del plano esquemático y el usuario avanza
/// con el botón «Siguiente». No usa GPS ni brújula.
struct NavegacionView: View {
    let lugar: LugarEPN
    let pasos: [PasoRuta]

    @Environment(\.dismiss) private var dismiss
    @State private var indice = 0
    @State private var llegado = false

    private var pasoActual: PasoRuta? {
        guard pasos.indices.contains(indice) else { return nil }
        return pasos[indice]
    }

    private var esUltimoPaso: Bool {
        indice >= pasos.count - 1
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                encabezado

                if llegado {
                    vistaLlegada
                } else {
                    contenido
                }

                Spacer(minLength: 12)
                botonera
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Navegación")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }

    // MARK: Encabezado

    private var encabezado: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: lugar.simbolo)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill((lugar.esLaboratorio ? Color.indigo : Color.teal).gradient)
                    )

                VStack(alignment: .leading, spacing: 1) {
                    Text(lugar.nombre)
                        .font(.subheadline.weight(.bold))
                        .lineLimit(1)
                    Text("\(lugar.edificio.id) · \(lugar.piso)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            ProgressView(
                value: Double(min(indice + 1, pasos.count)),
                total: Double(max(pasos.count, 1))
            )
            .tint(.accentColor)

            Text(llegado ? "Llegaste a tu destino" : "Paso \(indice + 1) de \(pasos.count)")
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
    }

    // MARK: Paso actual

    @ViewBuilder
    private var contenido: some View {
        if let paso = pasoActual {
            VStack(spacing: 14) {
                tarjetaPaso(paso)
                proximosPasos
            }
            .padding(16)
        } else {
            ContentUnavailableView(
                "Sin ruta",
                systemImage: "map",
                description: Text("No se pudo calcular la ruta hasta este lugar.")
            )
        }
    }

    private func tarjetaPaso(_ paso: PasoRuta) -> some View {
        VStack(spacing: 14) {
            Image(systemName: paso.simbolo)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 92, height: 92)
                .background(
                    Circle().fill(Color.accentColor.opacity(0.12))
                )

            Text(paso.instruccion)
                .font(.title3.weight(.bold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(paso.detalle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if paso.distancia > 0 {
                Label("\(paso.distancia) m", systemImage: "ruler")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color(.tertiarySystemFill)))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        )
    }

    // MARK: Próximos pasos

    @ViewBuilder
    private var proximosPasos: some View {
        let siguientes = Array(pasos.dropFirst(indice + 1).prefix(3))
        if !siguientes.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text("A continuación")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)
                    .padding(.top, 12)
                    .padding(.bottom, 6)

                ForEach(Array(siguientes.enumerated()), id: \.element.id) { posicion, paso in
                    HStack(spacing: 12) {
                        Image(systemName: paso.simbolo)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.tint)
                            .frame(width: 26, height: 26)
                            .background(Circle().fill(Color.accentColor.opacity(0.10)))

                        VStack(alignment: .leading, spacing: 1) {
                            Text(paso.instruccion)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                            Text(paso.detalle)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)

                    if posicion < siguientes.count - 1 {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .padding(.bottom, 8)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
        }
    }

    // MARK: Llegada

    private var vistaLlegada: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64, weight: .semibold))
                .foregroundStyle(.green)

            Text("¡Llegaste!")
                .font(.title.weight(.bold))

            Text(lugar.nombre)
                .font(.headline)
                .multilineTextAlignment(.center)

            Text("\(lugar.edificio.id) · \(lugar.piso)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("La ruta es una simulación del prototipo. En la versión real se usaría el plano indoor y la ubicación del dispositivo.")
                .font(.footnote)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }

    // MARK: Botonera

    private var botonera: some View {
        HStack(spacing: 10) {
            if llegado {
                Button {
                    dismiss()
                } label: {
                    Text("Finalizar")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.accentColor.gradient)
                        )
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    if indice > 0 {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            indice -= 1
                        }
                    }
                } label: {
                    Text("Anterior")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(indice > 0 ? Color.primary : Color.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                }
                .buttonStyle(.plain)
                .disabled(indice == 0)

                Button {
                    if esUltimoPaso {
                        withAnimation(.spring(duration: 0.35)) {
                            llegado = true
                        }
                    } else {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            indice += 1
                        }
                    }
                } label: {
                    Text(esUltimoPaso ? "Llegué" : "Siguiente")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.accentColor.gradient)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
}
