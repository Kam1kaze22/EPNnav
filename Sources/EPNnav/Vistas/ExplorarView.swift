import SwiftUI

/// Pantalla principal del usuario final: mapa, búsqueda y ruta.
///
/// El CRUD del Taller 05 queda detrás del icono de perfil: esta pantalla es la
/// que ve un estudiante que solo quiere llegar a un aula o laboratorio.
struct ExplorarView: View {
    let store: EPNNavStore
    let toast: AvisoToast
    @Binding var destino: LugarEPN?

    @State private var busqueda = ""
    @State private var pisoSeleccionado = "T"
    @State private var mostrarAdministracion = false
    @State private var navegacion: LugarEPN?
    @FocusState private var buscadorEnfocado: Bool

    private let pisos = ["T", "PB", "1", "2", "3", "4", "5"]

    init(store: EPNNavStore, toast: AvisoToast, destino: Binding<LugarEPN?>) {
        self.store = store
        self.toast = toast
        self._destino = destino
    }

    // MARK: Datos derivados

    private var resultados: [LugarEPN] {
        let consulta = busqueda.trimmingCharacters(in: .whitespacesAndNewlines)

        let base = store.lugares.filter { lugar in
            pisoSeleccionado == "T" || lugar.pisoCorto == pisoSeleccionado
        }

        guard !consulta.isEmpty else {
            return base.sorted { $0.nombre < $1.nombre }
        }

        return base
            .filter { lugar in
                lugar.nombre.localizedCaseInsensitiveContains(consulta)
                    || lugar.facultad.localizedCaseInsensitiveContains(consulta)
                    || lugar.edificio.id.localizedCaseInsensitiveContains(consulta)
                    || lugar.piso.localizedCaseInsensitiveContains(consulta)
            }
            .sorted { $0.nombre < $1.nombre }
    }

    private var edificiosDestacados: Set<String> {
        let filtrados = pisoSeleccionado == "T"
            ? store.lugares
            : store.lugares.filter { $0.pisoCorto == pisoSeleccionado }
        return Set(filtrados.map(\.edificio.id))
    }

    private var ruta: [CGPoint] {
        guard let destino,
              let bloque = MapaCampus.bloque(para: destino.edificio) else {
            return []
        }
        return MapaCampus.ruta(hasta: bloque)
    }

    private var metros: Int {
        MapaCampus.metros(ruta)
    }

    private var minutos: Int {
        MapaCampus.minutos(metros: metros)
    }

    // MARK: Cuerpo

    var body: some View {
        ZStack(alignment: .top) {
            MapaCampusView(
                destino: destino,
                ruta: ruta,
                edificiosDestacados: edificiosDestacados,
                espacioInferior: destino == nil ? 100 : 270,
                onTocarEdificio: { id in
                    let delEdificio = store.lugares.filter { $0.edificio.id == id }
                    let delPiso = delEdificio.filter {
                        pisoSeleccionado == "T" || $0.pisoCorto == pisoSeleccionado
                    }

                    if let lugar = delPiso.first ?? delEdificio.first {
                        seleccionar(lugar)
                    } else {
                        toast.mostrar("Sin lugares registrados en \(id)")
                    }
                },
                onTocarFondo: {
                    buscadorEnfocado = false
                }
            )
            .ignoresSafeArea()

            VStack(spacing: 10) {
                barraSuperior

                if buscadorEnfocado {
                    panelResultados
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if !buscadorEnfocado {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        selectorPiso
                            .padding(.trailing, 14)
                    }
                    Spacer()
                }
                .offset(y: -24)
                .transition(.opacity)
            }

            if let lugar = destino {
                VStack {
                    Spacer()

                    TarjetaRutaView(
                        lugar: lugar,
                        metros: metros,
                        minutos: minutos,
                        guardado: store.esGuardado(lugar),
                        onGuardar: {
                            store.alternarGuardado(lugar)
                            toast.mostrar(
                                store.esGuardado(lugar)
                                    ? "Guardado en tu lista"
                                    : "Quitado de guardados"
                            )
                        },
                        onCerrar: {
                            withAnimation(.spring(duration: 0.35)) {
                                destino = nil
                            }
                        },
                        onIniciar: {
                            navegacion = lugar
                        }
                    )
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(duration: 0.35), value: destino?.id)
        .onChange(of: destino?.id) { _, _ in
            guard let lugar = destino, pisos.contains(lugar.pisoCorto) else { return }
            pisoSeleccionado = lugar.pisoCorto
        }
        .sheet(isPresented: $mostrarAdministracion) {
            ListaLugaresView(store: store, toast: toast)
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(item: $navegacion) { lugar in
            NavegacionView(
                lugar: lugar,
                pasos: MapaCampus.pasos(ruta: ruta, destino: lugar)
            )
        }
    }

    // MARK: Barra superior

    private var barraSuperior: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.secondary)

                TextField("Buscar aulas, laboratorios, edificios…", text: $busqueda)
                    .focused($buscadorEnfocado)
                    .font(.subheadline)
                    .submitLabel(.search)
                    .onSubmit {
                        if let primero = resultados.first {
                            seleccionar(primero)
                        }
                    }

                if !busqueda.isEmpty {
                    Button {
                        busqueda = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Borrar búsqueda")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(
                .regularMaterial,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .shadow(color: .black.opacity(0.12), radius: 8, y: 3)

            Button {
                buscadorEnfocado = false
                mostrarAdministracion = true
            } label: {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(.tint)
                    .frame(width: 44, height: 44)
                    .background(.regularMaterial, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Administrar lugares")
            .accessibilityHint("Abre el CRUD del Taller 05.")
        }
    }

    // MARK: Resultados

    @ViewBuilder
    private var panelResultados: some View {
        let visibles = Array(resultados.prefix(6))

        VStack(spacing: 0) {
            if visibles.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    Text(
                        pisoSeleccionado == "T"
                            ? "Sin resultados en el campus"
                            : "Sin resultados en el piso \(pisoSeleccionado)"
                    )
                    .font(.subheadline.weight(.semibold))

                    Text("Prueba con otro nombre, edificio o facultad.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ForEach(visibles) { lugar in
                    Button {
                        seleccionar(lugar)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: lugar.simbolo)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(
                                    Circle().fill(
                                        (lugar.esLaboratorio ? Color.indigo : Color.teal).gradient
                                    )
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(lugar.nombre)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)

                                Text("\(lugar.facultad) · \(lugar.ubicacion)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }

                            Spacer(minLength: 8)

                            Image(systemName: "arrow.up.left")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if lugar.id != visibles.last?.id {
                        Divider().padding(.leading, 58)
                    }
                }
            }
        }
        .background(
            .regularMaterial,
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
    }

    // MARK: Selector de piso

    private var selectorPiso: some View {
        VStack(spacing: 0) {
            Text("PISO")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.top, 8)
                .padding(.bottom, 4)

            ForEach(pisos, id: \.self) { piso in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        pisoSeleccionado = piso
                    }
                } label: {
                    Text(piso)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(pisoSeleccionado == piso ? Color.white : Color.primary)
                        .frame(width: 34, height: 30)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(pisoSeleccionado == piso ? Color.accentColor : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(piso == "T" ? "Todos los pisos" : "Piso \(piso)")
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 6)
        }
        .background(
            .regularMaterial,
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }

    // MARK: Acciones

    private func seleccionar(_ lugar: LugarEPN) {
        withAnimation(.spring(duration: 0.35)) {
            destino = lugar
            if pisos.contains(lugar.pisoCorto) {
                pisoSeleccionado = lugar.pisoCorto
            }
        }
        buscadorEnfocado = false
    }
}
