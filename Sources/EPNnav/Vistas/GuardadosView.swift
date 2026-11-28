import SwiftUI

/// Lugares que el usuario marcó con el botón de guardar.
struct GuardadosView: View {
    let store: EPNNavStore
    let onComoLlegar: (LugarEPN) -> Void

    @State private var seleccionado: LugarEPN?

    private var guardados: [LugarEPN] {
        store.lugaresGuardados
    }

    var body: some View {
        NavigationStack {
            Group {
                if guardados.isEmpty {
                    ContentUnavailableView(
                        "Sin guardados",
                        systemImage: "bookmark.slash",
                        description: Text("Guarda un lugar desde la tarjeta de ruta para tenerlo a mano.")
                    )
                } else {
                    List {
                        Section {
                            ForEach(guardados) { lugar in
                                Button {
                                    seleccionado = lugar
                                } label: {
                                    FilaLugarView(
                                        lugar: lugar,
                                        pista: "Toca para ver el detalle y cómo llegar."
                                    )
                                }
                                .buttonStyle(.plain)
                                .listRowInsets(
                                    EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16)
                                )
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        store.alternarGuardado(lugar)
                                    } label: {
                                        Label("Quitar", systemImage: "bookmark.slash")
                                    }
                                }
                            }
                        } header: {
                            Text("\(guardados.count) lugares guardados")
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
            .navigationTitle("Guardados")
            .sheet(item: $seleccionado) { lugar in
                DetalleLugarView(
                    lugar: lugar,
                    guardado: store.esGuardado(lugar),
                    onGuardar: {
                        store.alternarGuardado(lugar)
                    },
                    onComoLlegar: {
                        seleccionado = nil
                        onComoLlegar(lugar)
                    }
                )
                .presentationDragIndicator(.visible)
            }
        }
    }
}
