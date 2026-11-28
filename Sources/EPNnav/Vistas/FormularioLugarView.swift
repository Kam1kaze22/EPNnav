import SwiftUI

/// Formulario modal para **crear** o **editar** un lugar del campus.
///
/// Es la misma vista para los dos casos: si `lugarParaEditar` viene con datos,
/// el botón Guardar actualiza; si viene `nil`, agrega.
struct FormularioLugarView: View {
    @Environment(\.dismiss) private var dismiss

    private let store: EPNNavStore
    private let lugarParaEditar: LugarEPN?

    @State private var nombre: String
    @State private var edificio: EdificioEPN
    @State private var piso: String
    @State private var esLaboratorio: Bool

    /// Pisos disponibles. `PB` es planta baja.
    private let pisos = ["PB", "Piso 1", "Piso 2", "Piso 3", "Piso 4", "Piso 5"]

    init(store: EPNNavStore, lugarParaEditar: LugarEPN? = nil) {
        self.store = store
        self.lugarParaEditar = lugarParaEditar
        _nombre = State(initialValue: lugarParaEditar?.nombre ?? "")
        _edificio = State(initialValue: lugarParaEditar?.edificio ?? EdificioEPN.predeterminado)
        _piso = State(initialValue: lugarParaEditar?.piso ?? "PB")
        _esLaboratorio = State(initialValue: lugarParaEditar?.esLaboratorio ?? false)
    }

    private var esEdicion: Bool { lugarParaEditar != nil }

    private var puedeGuardar: Bool {
        !nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nombre del aula o laboratorio", text: $nombre)
                        .textInputAutocapitalization(.words)

                    Picker("Edificio", selection: $edificio) {
                        ForEach(EdificioEPN.todos) { valor in
                            Text(valor.etiqueta).tag(valor)
                        }
                    }

                    Picker("Piso", selection: $piso) {
                        ForEach(pisos, id: \.self) { valor in
                            Text(valor).tag(valor)
                        }
                    }
                } header: {
                    Text("Información del lugar")
                } footer: {
                    Text("\(edificio.facultad) · \(edificio.id). El nombre es obligatorio; el edificio y el piso se eligen de la lista del campus.")
                }

                Section {
                    Toggle("Es laboratorio / taller", isOn: $esLaboratorio)
                } footer: {
                    Text("Los laboratorios se muestran con un icono distinto en la lista.")
                }
            }
            .navigationTitle(esEdicion ? "Editar lugar" : "Nuevo lugar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { guardar() }
                        .disabled(!puedeGuardar)
                }
            }
        }
    }

    private func guardar() {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else { return }

        if let existente = lugarParaEditar {
            var actualizado = existente
            actualizado.nombre = nombreLimpio
            actualizado.edificio = edificio
            actualizado.piso = piso
            actualizado.esLaboratorio = esLaboratorio
            store.actualizar(actualizado)
        } else {
            store.agregar(
                LugarEPN(
                    nombre: nombreLimpio,
                    edificio: edificio,
                    piso: piso,
                    esLaboratorio: esLaboratorio
                )
            )
        }

        dismiss()
    }
}
