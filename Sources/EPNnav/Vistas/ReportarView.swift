import SwiftUI

/// Formulario para reportar un problema del campus.
///
/// Es una simulación: no hay backend, el envío solo muestra el banner de éxito.
struct ReportarView: View {
    let toast: AvisoToast

    @State private var tipo = TipoReporte.lugarIncorrecto
    @State private var lugar = ""
    @State private var detalle = ""
    @FocusState private var detalleEnfocado: Bool

    private enum TipoReporte: String, CaseIterable, Identifiable {
        case lugarIncorrecto = "Lugar incorrecto"
        case rutaEquivocada = "Ruta equivocada"
        case edificioCerrado = "Edificio cerrado"
        case otro = "Otro"

        var id: String { rawValue }
    }

    private var puedeEnviar: Bool {
        !detalle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Tipo", selection: $tipo) {
                        ForEach(TipoReporte.allCases) { tipo in
                            Text(tipo.rawValue).tag(tipo)
                        }
                    }

                    TextField("Lugar o edificio (opcional)", text: $lugar)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("¿Qué quieres reportar?")
                } footer: {
                    Text("Los reportes son de ejemplo: no se envían a ningún servidor.")
                }

                Section("Detalle") {
                    TextEditor(text: $detalle)
                        .frame(minHeight: 120)
                        .focused($detalleEnfocado)
                }

                Section {
                    Button {
                        enviar()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Enviar reporte", systemImage: "paperplane.fill")
                                .font(.subheadline.weight(.bold))
                            Spacer()
                        }
                    }
                    .disabled(!puedeEnviar)
                }
            }
            .navigationTitle("Reportar")
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func enviar() {
        let resumen = lugar.trimmingCharacters(in: .whitespacesAndNewlines)

        detalle = ""
        lugar = ""
        detalleEnfocado = false

        toast.mostrar(
            resumen.isEmpty
                ? "Reporte enviado (simulación)"
                : "Reporte de \(resumen) enviado (simulación)"
        )
    }
}
