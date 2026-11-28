import SwiftUI

/// Ficha de consulta de un lugar. Solo lectura: la usa el usuario final.
struct DetalleLugarView: View {
    let lugar: LugarEPN
    var onGuardar: (() -> Void)? = nil
    var onComoLlegar: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var estaGuardado: Bool

    init(
        lugar: LugarEPN,
        guardado: Bool = false,
        onGuardar: (() -> Void)? = nil,
        onComoLlegar: (() -> Void)? = nil
    ) {
        self.lugar = lugar
        self.onGuardar = onGuardar
        self.onComoLlegar = onComoLlegar
        _estaGuardado = State(initialValue: guardado)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    encabezado
                    tarjetaDeDatos
                    if let onComoLlegar {
                        botonComoLlegar(onComoLlegar)
                    }
                    notaDeRol
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Detalle del lugar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let onGuardar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            estaGuardado.toggle()
                            onGuardar()
                        } label: {
                            Image(systemName: estaGuardado ? "bookmark.fill" : "bookmark")
                        }
                        .accessibilityLabel(estaGuardado ? "Quitar de guardados" : "Guardar lugar")
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }

    // MARK: Encabezado

    private var encabezado: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: lugar.simbolo)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill((lugar.esLaboratorio ? Color.indigo : Color.teal).gradient)
                )

            Text(lugar.nombre)
                .font(.title2.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)

            Text(lugar.facultad)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Datos

    private var tarjetaDeDatos: some View {
        VStack(spacing: 0) {
            fila("Edificio", lugar.edificio.id, "building.2")
            Divider().padding(.leading, 46)
            fila("Facultad", lugar.edificio.facultad, "graduationcap")
            Divider().padding(.leading, 46)
            fila("Piso", lugar.piso, "square.stack.3d.up")
            Divider().padding(.leading, 46)
            fila("Tipo", lugar.etiqueta, lugar.esLaboratorio ? "desktopcomputer" : "mappin.and.ellipse")
        }
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private func fila(_ titulo: String, _ valor: String, _ simbolo: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: simbolo)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.tint)
                .frame(width: 22)

            Text(titulo)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer(minLength: 12)

            Text(valor)
                .font(.subheadline.weight(.medium))
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }

    // MARK: Cómo llegar

    private func botonComoLlegar(_ accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                Image(systemName: "location.north.fill")
                    .font(.system(size: 15, weight: .bold))
                Text("Cómo llegar")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.accentColor.gradient)
            )
        }
        .buttonStyle(.plain)
        .accessibilityHint("Vuelve al mapa y traza la ruta.")
    }

    // MARK: Nota

    private var notaDeRol: some View {
        Label {
            Text("Vista de **consulta**. Para agregar, editar o eliminar lugares usa el icono de perfil en Explorar.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } icon: {
            Image(systemName: "info.circle")
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.tertiarySystemGroupedBackground))
        )
    }
}
