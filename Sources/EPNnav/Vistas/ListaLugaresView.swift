import SwiftUI

/// Pantalla de listado (Read) con el FAB de creación y el flujo de borrado.
struct ListaLugaresView: View {
    private let store: EPNNavStore
    private let toast: AvisoToast

    @Environment(\.dismiss) private var dismiss

    /// Envoltorio para usar una sola hoja con crear y editar.
    private struct DestinoFormulario: Identifiable {
        let id = UUID()
        let lugar: LugarEPN?
    }

    @State private var destino: DestinoFormulario?
    @State private var lugarAEliminar: LugarEPN?
    @State private var confirmarEliminacion = false

    init(store: EPNNavStore, toast: AvisoToast) {
        self.store = store
        self.toast = toast
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            NavigationStack {
                ZStack(alignment: .bottomTrailing) {
                    contenido

                    botonFlotante
                        .padding(.trailing, 20)
                        .padding(.bottom, 24)
                }
                .navigationTitle("Administrar")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cerrar") { dismiss() }
                    }
                }
                .sheet(item: $destino) { destino in
                    FormularioLugarView(store: store, lugarParaEditar: destino.lugar)
                        .presentationDragIndicator(.visible)
                }
                .confirmationDialog(
                    "¿Eliminar este lugar?",
                    isPresented: $confirmarEliminacion,
                    titleVisibility: .visible,
                    presenting: lugarAEliminar
                ) { lugar in
                    Button("Eliminar", role: .destructive) {
                        eliminar(lugar)
                    }
                    Button("Cancelar", role: .cancel) {}
                } message: { lugar in
                    Text("Se quitará «\(lugar.nombre)» de la lista. Esta acción no se puede deshacer.")
                }
            }

            if let mensaje = toast.mensaje {
                ToastBannerView(mensaje: mensaje)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.35), value: toast.mensaje)
    }

    // MARK: Lista

    @ViewBuilder
    private var contenido: some View {
        if store.lugares.isEmpty {
            ContentUnavailableView(
                "Sin lugares",
                systemImage: "mappin.slash",
                description: Text("Toca el botón + para registrar el primer lugar del campus.")
            )
        } else {
            List {
                Section {
                    ForEach(store.lugares) { lugar in
                        FilaLugarView(
                            lugar: lugar,
                            pista: "Toca para editar. Mantén presionado para editar o eliminar."
                        )
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                destino = DestinoFormulario(lugar: lugar)
                            }
                            .contextMenu {
                                Button {
                                    destino = DestinoFormulario(lugar: lugar)
                                } label: {
                                    Label("Editar", systemImage: "pencil")
                                }

                                Button(role: .destructive) {
                                    lugarAEliminar = lugar
                                    confirmarEliminacion = true
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    lugarAEliminar = lugar
                                    confirmarEliminacion = true
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                            }
                    }
                } header: {
                    HStack {
                        Text("\(store.lugares.count) lugares registrados")
                        Spacer()
                        Text("Mantén presionado para más opciones")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textCase(nil)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
        }
    }

    // MARK: FAB

    private var botonFlotante: some View {
        Button {
            destino = DestinoFormulario(lugar: nil)
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(
                    Circle().fill(Color.accentColor.gradient)
                )
                .shadow(color: Color.accentColor.opacity(0.45), radius: 12, y: 5)
        }
        .accessibilityLabel("Agregar lugar")
        .accessibilityHint("Abre el formulario para registrar un lugar nuevo.")
    }

    // MARK: Acciones

    private func eliminar(_ lugar: LugarEPN) {
        withAnimation(.easeInOut(duration: 0.25)) {
            store.eliminar(lugar)
        }
        toast.mostrar("«\(lugar.nombre)» eliminado")
    }
}
