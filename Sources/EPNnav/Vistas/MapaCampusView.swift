import SwiftUI

/// Mapa esquemático del campus con la ruta hacia el destino.
///
/// Es un prototipo: las posiciones son **normalizadas** (0...1), no coordenadas
/// GPS. Ver `Modelos/MapaCampus.swift`.
struct MapaCampusView: View {
    let destino: LugarEPN?
    let ruta: [CGPoint]
    let edificiosDestacados: Set<String>
    let espacioInferior: CGFloat
    let onTocarEdificio: (String) -> Void
    let onTocarFondo: () -> Void

    @State private var escalaBase: CGFloat = 1
    @GestureState private var escalaGesto: CGFloat = 1
    @State private var desplazamientoBase: CGSize = .zero
    @GestureState private var arrastreGesto: CGSize = .zero
    @State private var pulso = false

    private let fondo = Color(red: 0.93, green: 0.92, blue: 0.88)
    private let verde = Color(red: 0.78, green: 0.87, blue: 0.73)
    private let verdeOscuro = Color(red: 0.55, green: 0.72, blue: 0.50)
    private let camino = Color(red: 0.99, green: 0.99, blue: 0.97)
    private let edificio = Color(red: 0.86, green: 0.86, blue: 0.84)
    private let edificioBorde = Color(red: 0.76, green: 0.76, blue: 0.74)

    var body: some View {
        GeometryReader { proxy in
            let tamano = proxy.size
            let escala = min(max(escalaBase * escalaGesto, 1), 3)
            let desplazamiento = CGSize(
                width: desplazamientoBase.width + arrastreGesto.width,
                height: desplazamientoBase.height + arrastreGesto.height
            )
            let desplazamientoRuta = desplazamientoParaRuta(tamano: tamano)

            ZStack {
                fondo

                mapa(tamano: tamano)
                    .scaleEffect(escala)
                    .offset(
                        x: desplazamiento.width,
                        y: desplazamiento.height + desplazamientoRuta
                    )
                    .animation(.spring(duration: 0.45), value: desplazamientoRuta)
                    .gesture(gestoArrastre(tamano: tamano))
                    .simultaneousGesture(gestoZoom(tamano: tamano))
                    .onTapGesture { onTocarFondo() }

                botonUbicacion
            }
            .clipped()
            .onAppear {
                withAnimation(.easeInOut(duration: 1.7).repeatForever(autoreverses: true)) {
                    pulso = true
                }
            }
        }
    }

    // MARK: Mapa

    private func mapa(tamano: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            Canvas { contexto, tamanoCanvas in
                dibujar(contexto: &contexto, tamano: tamanoCanvas)
            }
            .frame(width: tamano.width, height: tamano.height)

            ForEach(MapaCampus.bloques) { bloque in
                bloqueView(bloque, tamano: tamano)
            }

            if let destino,
               let bloque = MapaCampus.bloque(para: destino.edificio) {
                pinDestino(destino: destino, bloque: bloque, tamano: tamano)
            }

            puntoUsuario(tamano: tamano)
        }
        .frame(width: tamano.width, height: tamano.height)
    }

    // MARK: Dibujo base

    private func dibujar(contexto: inout GraphicsContext, tamano: CGSize) {
        func punto(_ p: CGPoint) -> CGPoint {
            CGPoint(x: p.x * tamano.width, y: p.y * tamano.height)
        }

        func rectangulo(_ r: CGRect) -> CGRect {
            CGRect(
                x: r.minX * tamano.width,
                y: r.minY * tamano.height,
                width: r.width * tamano.width,
                height: r.height * tamano.height
            )
        }

        contexto.fill(
            Path(CGRect(origin: .zero, size: tamano)),
            with: .color(fondo)
        )

        contexto.fill(
            Path(roundedRect: rectangulo(MapaCampus.plaza), cornerRadius: 10),
            with: .color(verde)
        )

        let radio = tamano.width * 0.011
        for arbol in MapaCampus.arboles {
            let centro = punto(arbol)
            let circulo = CGRect(
                x: centro.x - radio,
                y: centro.y - radio,
                width: radio * 2,
                height: radio * 2
            )
            contexto.fill(Path(ellipseIn: circulo), with: .color(verdeOscuro))
        }

        for caminoRect in MapaCampus.caminos {
            contexto.fill(
                Path(roundedRect: rectangulo(caminoRect), cornerRadius: 3),
                with: .color(camino)
            )
        }

        guard ruta.count > 1 else { return }

        var caminoRuta = Path()
        caminoRuta.move(to: punto(ruta[0]))
        for puntoRuta in ruta.dropFirst() {
            caminoRuta.addLine(to: punto(puntoRuta))
        }

        contexto.stroke(
            caminoRuta,
            with: .color(.white),
            style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round)
        )

        contexto.stroke(
            caminoRuta,
            with: .color(Color(red: 0.10, green: 0.45, blue: 0.95)),
            style: StrokeStyle(
                lineWidth: 5,
                lineCap: .round,
                lineJoin: .round,
                dash: [0.1, 10]
            )
        )
    }

    // MARK: Edificios

    private func bloqueView(_ bloque: BloqueMapa, tamano: CGSize) -> some View {
        let esDestino = destino?.edificio.id == bloque.id
        let destacado = edificiosDestacados.contains(bloque.id)
        let ancho = bloque.rect.width * tamano.width
        let alto = bloque.rect.height * tamano.height

        return Button {
            onTocarEdificio(bloque.id)
        } label: {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(esDestino ? Color.accentColor : edificio)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .strokeBorder(
                                esDestino ? Color.accentColor : edificioBorde,
                                lineWidth: 1
                            )
                    )

                Text(bloque.etiqueta)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(esDestino ? Color.white : Color.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if destacado && !esDestino {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 7, height: 7)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 1.5))
                        .padding(4)
                }
            }
            .frame(width: ancho, height: alto)
            .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .position(
            x: bloque.rect.midX * tamano.width,
            y: bloque.rect.midY * tamano.height
        )
        .accessibilityLabel("\(bloque.id)")
        .accessibilityHint("Toca para ver los lugares de este edificio.")
    }

    // MARK: Destino

    private func pinDestino(
        destino: LugarEPN,
        bloque: BloqueMapa,
        tamano: CGSize
    ) -> some View {
        VStack(spacing: 3) {
            Text(destino.edificio.id)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(.white)
                        .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
                )

            PinMapa(esLaboratorio: destino.esLaboratorio)
        }
        .position(
            x: bloque.entrada.x * tamano.width,
            y: bloque.entrada.y * tamano.height - 30
        )
    }

    // MARK: Usuario

    private func puntoUsuario(tamano: CGSize) -> some View {
        let posicion = CGPoint(
            x: MapaCampus.usuario.x * tamano.width,
            y: MapaCampus.usuario.y * tamano.height
        )

        return HStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.16))
                    .frame(width: 50, height: 50)
                    .scaleEffect(pulso ? 1 : 0.76)

                Circle()
                    .fill(.white)
                    .frame(width: 22, height: 22)
                    .shadow(color: .black.opacity(0.2), radius: 3, y: 1)

                Circle()
                    .fill(Color.blue)
                    .frame(width: 13, height: 13)
            }
            .frame(width: 50, height: 50)

            Text("Tu ubicación")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(.white.opacity(0.92))
                        .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
                )
        }
        .position(x: posicion.x + 34, y: posicion.y - 6)
    }

    // MARK: Botón de ubicación

    private var botonUbicacion: some View {
        VStack {
            Spacer()

            HStack {
                Spacer()

                Button {
                    withAnimation(.spring(duration: 0.4)) {
                        escalaBase = 1
                        desplazamientoBase = .zero
                    }
                } label: {
                    Image(systemName: "location.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 46, height: 46)
                        .background(.regularMaterial, in: Circle())
                        .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Centrar en mi ubicación")
                .padding(.trailing, 16)
                .padding(.bottom, espacioInferior)
            }
        }
    }

    // MARK: Gestos

    private func gestoArrastre(tamano: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .updating($arrastreGesto) { valor, estado, _ in
                estado = valor.translation
            }
            .onEnded { valor in
                desplazamientoBase.width += valor.translation.width
                desplazamientoBase.height += valor.translation.height
                limitar(tamano: tamano)
            }
    }

    private func gestoZoom(tamano: CGSize) -> some Gesture {
        MagnifyGesture()
            .updating($escalaGesto) { valor, estado, _ in
                estado = valor.magnification
            }
            .onEnded { valor in
                escalaBase = min(max(escalaBase * valor.magnification, 1), 3)
                limitar(tamano: tamano)
            }
    }

    private func limitar(tamano: CGSize) {
        let maxX = tamano.width * (escalaBase - 1) / 2
        let maxY = tamano.height * (escalaBase - 1) / 2
        desplazamientoBase.width = min(max(desplazamientoBase.width, -maxX), maxX)
        desplazamientoBase.height = min(max(desplazamientoBase.height, -maxY), maxY)
    }

    private func desplazamientoParaRuta(tamano: CGSize) -> CGFloat {
        guard let destino,
              let bloque = MapaCampus.bloque(para: destino.edificio),
              bloque.entrada.y > 0.55 else {
            return 0
        }
        return -tamano.height * 0.18
    }
}

// MARK: - Pin

private struct PinMapa: View {
    let esLaboratorio: Bool

    private let rojo = Color(red: 0.92, green: 0.23, blue: 0.20)

    var body: some View {
        VStack(spacing: -2) {
            ZStack {
                Circle()
                    .fill(rojo)
                    .frame(width: 34, height: 34)

                Image(systemName: esLaboratorio ? "desktopcomputer" : "mappin")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
            }

            Triangulo()
                .fill(rojo)
                .frame(width: 12, height: 7)
        }
        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
    }
}

private struct Triangulo: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
