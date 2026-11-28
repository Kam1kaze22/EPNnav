import CoreGraphics
import Foundation

/// Lado del campus por el que se accede a un edificio.
enum LadoMapa {
    case arriba
    case abajo
    case izquierda
    case derecha
    case centro
}

/// Bloque dibujado en el mapa esquemático del campus.
struct BloqueMapa: Identifiable {
    /// Coincide con `EdificioEPN.id`.
    let id: String
    /// Texto corto que se dibuja dentro del bloque.
    let etiqueta: String
    /// Rectángulo normalizado (0...1) dentro del área del mapa.
    let rect: CGRect
    /// Punto de acceso al edificio, sobre el pasillo.
    let entrada: CGPoint
    /// Lado del campus donde está el acceso.
    let lado: LadoMapa
}

/// Paso de la ruta para la pantalla de navegación.
struct PasoRuta: Identifiable {
    let id = UUID()
    let instruccion: String
    let detalle: String
    let simbolo: String
    /// Metros del tramo. Cero en el paso de llegada.
    let distancia: Int
}

/// Layout del campus para el prototipo de navegación.
///
/// **No son coordenadas GPS.** Es un plano esquemático en un espacio
/// normalizado 0...1, pensado para que el prototipo se vea como el mockup.
/// Cuando haya plano real, se sustituye este archivo por `MapKit` con
/// coordenadas verdaderas y las vistas no cambian.
enum MapaCampus {
    // MARK: Posición del usuario

    /// Posición simulada del usuario (entrada sur del campus).
    static let usuario = CGPoint(x: 0.50, y: 0.83)

    /// Punto de la red de pasillos más cercano al usuario.
    static let conexionUsuario = CGPoint(x: 0.50, y: 0.83)

    // MARK: Escala

    /// Ancho aproximado del campus en metros.
    static let anchoEnMetros: Double = 360

    /// Relación alto/ancho del plano, para que los metros sean coherentes.
    static let altoRelativo: Double = 1.45

    // MARK: Geometría

    /// Plaza verde central. Los edificios y los pasillos se dibujan encima.
    static let plaza = CGRect(x: 0.21, y: 0.165, width: 0.58, height: 0.665)

    /// Pasillos del campus: tres horizontales y tres verticales.
    static let caminos: [CGRect] = [
        CGRect(x: 0.02, y: 0.156, width: 0.96, height: 0.018),
        CGRect(x: 0.02, y: 0.491, width: 0.96, height: 0.018),
        CGRect(x: 0.02, y: 0.821, width: 0.96, height: 0.018),
        CGRect(x: 0.201, y: 0.02, width: 0.018, height: 0.96),
        CGRect(x: 0.491, y: 0.02, width: 0.018, height: 0.96),
        CGRect(x: 0.781, y: 0.02, width: 0.018, height: 0.96),
    ]

    /// Árboles decorativos de la plaza (coordenadas normalizadas).
    static let arboles: [CGPoint] = [
        CGPoint(x: 0.24, y: 0.26), CGPoint(x: 0.25, y: 0.33),
        CGPoint(x: 0.26, y: 0.42), CGPoint(x: 0.33, y: 0.45),
        CGPoint(x: 0.41, y: 0.41), CGPoint(x: 0.46, y: 0.38),
        CGPoint(x: 0.26, y: 0.58), CGPoint(x: 0.34, y: 0.66),
        CGPoint(x: 0.42, y: 0.73), CGPoint(x: 0.27, y: 0.75),
        CGPoint(x: 0.57, y: 0.24), CGPoint(x: 0.64, y: 0.30),
        CGPoint(x: 0.71, y: 0.23), CGPoint(x: 0.74, y: 0.36),
        CGPoint(x: 0.58, y: 0.36), CGPoint(x: 0.58, y: 0.58),
        CGPoint(x: 0.66, y: 0.64), CGPoint(x: 0.73, y: 0.57),
        CGPoint(x: 0.57, y: 0.75), CGPoint(x: 0.68, y: 0.76),
        CGPoint(x: 0.74, y: 0.70),
    ]

    // MARK: Edificios

    /// Edificios dibujados: 16 en el perímetro y el Central en la plaza.
    static let bloques: [BloqueMapa] = {
        let columnas: [CGFloat] = [0.04, 0.28, 0.52, 0.76]
        let ancho: CGFloat = 0.20
        let filasLaterales: [CGFloat] = [0.20, 0.35, 0.50, 0.65]
        let altoLateral: CGFloat = 0.12

        var resultado: [BloqueMapa] = []

        // Fila superior: 1...4
        for (indice, x) in columnas.enumerated() {
            let numero = indice + 1
            let rect = CGRect(x: x, y: 0.04, width: ancho, height: 0.11)
            resultado.append(
                BloqueMapa(
                    id: "Edificio \(numero)",
                    etiqueta: "E\(numero)",
                    rect: rect,
                    entrada: CGPoint(x: rect.midX, y: 0.165),
                    lado: .arriba
                )
            )
        }

        // Columna derecha: 5...8
        for (indice, y) in filasLaterales.enumerated() {
            let numero = indice + 5
            let rect = CGRect(x: 0.80, y: y, width: 0.16, height: altoLateral)
            resultado.append(
                BloqueMapa(
                    id: "Edificio \(numero)",
                    etiqueta: "E\(numero)",
                    rect: rect,
                    entrada: CGPoint(x: 0.79, y: rect.midY),
                    lado: .derecha
                )
            )
        }

        // Fila inferior: 9...12
        for (indice, x) in columnas.enumerated() {
            let numero = indice + 9
            let rect = CGRect(x: x, y: 0.84, width: ancho, height: 0.11)
            resultado.append(
                BloqueMapa(
                    id: "Edificio \(numero)",
                    etiqueta: "E\(numero)",
                    rect: rect,
                    entrada: CGPoint(x: rect.midX, y: 0.83),
                    lado: .abajo
                )
            )
        }

        // Columna izquierda: 13...16
        for (indice, y) in filasLaterales.enumerated() {
            let numero = indice + 13
            let rect = CGRect(x: 0.04, y: y, width: 0.16, height: altoLateral)
            resultado.append(
                BloqueMapa(
                    id: "Edificio \(numero)",
                    etiqueta: "E\(numero)",
                    rect: rect,
                    entrada: CGPoint(x: 0.21, y: rect.midY),
                    lado: .izquierda
                )
            )
        }

        // Edificio Central, dentro de la plaza
        let rectCentral = CGRect(x: 0.28, y: 0.22, width: 0.20, height: 0.12)
        resultado.append(
            BloqueMapa(
                id: "Edificio Central",
                etiqueta: "Central",
                rect: rectCentral,
                entrada: CGPoint(x: 0.50, y: rectCentral.midY),
                lado: .centro
            )
        )

        return resultado
    }()

    /// Devuelve el bloque que corresponde a un edificio.
    static func bloque(para edificio: EdificioEPN) -> BloqueMapa? {
        bloques.first { $0.id == edificio.id }
    }

    // MARK: Ruta

    /// Ruta desde la entrada del campus hasta el acceso de un edificio.
    ///
    /// Recorre los pasillos: primero se une al pasillo inferior, luego sube o
    /// baja por el pasillo vertical central y termina en el acceso.
    static func ruta(hasta bloque: BloqueMapa) -> [CGPoint] {
        var puntos: [CGPoint] = [usuario, conexionUsuario]

        switch bloque.lado {
        case .arriba:
            puntos.append(CGPoint(x: 0.50, y: 0.165))
            puntos.append(bloque.entrada)

        case .abajo:
            puntos.append(bloque.entrada)

        case .izquierda:
            let y = pasilloHorizontal(masCercanoA: bloque.entrada.y)
            puntos.append(CGPoint(x: 0.50, y: y))
            puntos.append(CGPoint(x: 0.21, y: y))
            puntos.append(bloque.entrada)

        case .derecha:
            let y = pasilloHorizontal(masCercanoA: bloque.entrada.y)
            puntos.append(CGPoint(x: 0.50, y: y))
            puntos.append(CGPoint(x: 0.79, y: y))
            puntos.append(bloque.entrada)

        case .centro:
            puntos.append(bloque.entrada)
        }

        return simplificar(puntos)
    }

    /// Distancia aproximada en metros de una ruta normalizada.
    static func metros(_ puntos: [CGPoint]) -> Int {
        guard puntos.count > 1 else { return 0 }

        var total: Double = 0
        for indice in 1..<puntos.count {
            let a = puntos[indice - 1]
            let b = puntos[indice]
            let dx = Double(b.x - a.x) * anchoEnMetros
            let dy = Double(b.y - a.y) * anchoEnMetros * altoRelativo
            total += hypot(dx, dy)
        }
        return Int(total.rounded())
    }

    /// Minutos caminando a 80 m/min, con mínimo de 1.
    static func minutos(metros: Int) -> Int {
        max(1, Int((Double(metros) / 80).rounded(.up)))
    }

    // MARK: Indicaciones

    /// Convierte la ruta en pasos legibles para la pantalla de navegación.
    static func pasos(ruta: [CGPoint], destino: LugarEPN) -> [PasoRuta] {
        let llegada = PasoRuta(
            instruccion: "Llegaste a \(destino.edificio.id)",
            detalle: "\(destino.nombre) está en \(destino.piso).",
            simbolo: "flag.checkered",
            distancia: 0
        )

        guard ruta.count > 1 else { return [llegada] }

        var resultado: [PasoRuta] = []
        let inicial = direccion(de: ruta[0], a: ruta[1])
        let distanciaInicial = metros([ruta[0], ruta[1]])

        resultado.append(
            PasoRuta(
                instruccion: "Camina hacia el \(inicial.nombre)",
                detalle: "Sal de tu ubicación y sigue el pasillo.",
                simbolo: inicial.simbolo,
                distancia: distanciaInicial
            )
        )

        for indice in 1..<(ruta.count - 1) {
            let anterior = direccion(de: ruta[indice - 1], a: ruta[indice])
            let siguiente = direccion(de: ruta[indice], a: ruta[indice + 1])
            let distancia = metros([ruta[indice], ruta[indice + 1]])
            let giro = giro(desde: anterior, hasta: siguiente)

            resultado.append(
                PasoRuta(
                    instruccion: "\(giro) y camina hacia el \(siguiente.nombre)",
                    detalle: "Continúa \(distancia) m por el pasillo.",
                    simbolo: siguiente.simbolo,
                    distancia: distancia
                )
            )
        }

        resultado.append(llegada)
        return resultado
    }

    // MARK: Utilidades

    private struct Direccion {
        let nombre: String
        let simbolo: String
        let vector: CGPoint
    }

    private static func direccion(de a: CGPoint, a b: CGPoint) -> Direccion {
        let dx = b.x - a.x
        let dy = b.y - a.y

        if abs(dx) >= abs(dy) {
            if dx >= 0 {
                return Direccion(nombre: "este", simbolo: "arrow.right", vector: CGPoint(x: 1, y: 0))
            } else {
                return Direccion(nombre: "oeste", simbolo: "arrow.left", vector: CGPoint(x: -1, y: 0))
            }
        } else {
            if dy >= 0 {
                return Direccion(nombre: "sur", simbolo: "arrow.down", vector: CGPoint(x: 0, y: 1))
            } else {
                return Direccion(nombre: "norte", simbolo: "arrow.up", vector: CGPoint(x: 0, y: -1))
            }
        }
    }

    private static func giro(desde anterior: Direccion, hasta siguiente: Direccion) -> String {
        let cruz = anterior.vector.x * siguiente.vector.y
                 - anterior.vector.y * siguiente.vector.x

        if abs(cruz) < 0.001 { return "Continúa recto" }
        return cruz > 0 ? "Gira a la derecha" : "Gira a la izquierda"
    }

    private static func pasilloHorizontal(masCercanoA y: CGFloat) -> CGFloat {
        [0.165, 0.50, 0.83].min { abs($0 - y) < abs($1 - y) } ?? 0.50
    }

    /// Quita puntos duplicados y vértices intermedios de tramos rectos.
    private static func simplificar(_ puntos: [CGPoint]) -> [CGPoint] {
        var sinDuplicados: [CGPoint] = []

        for punto in puntos {
            if let ultimo = sinDuplicados.last,
               abs(ultimo.x - punto.x) < 0.0001,
               abs(ultimo.y - punto.y) < 0.0001 {
                continue
            }
            sinDuplicados.append(punto)
        }

        guard sinDuplicados.count > 2 else { return sinDuplicados }

        var resultado: [CGPoint] = [sinDuplicados[0]]

        for indice in 1..<(sinDuplicados.count - 1) {
            let anterior = resultado[resultado.count - 1]
            let actual = sinDuplicados[indice]
            let siguiente = sinDuplicados[indice + 1]

            let cruz = (actual.x - anterior.x) * (siguiente.y - actual.y)
                     - (actual.y - anterior.y) * (siguiente.x - actual.x)

            if abs(cruz) > 0.0001 {
                resultado.append(actual)
            }
        }

        resultado.append(sinDuplicados[sinDuplicados.count - 1])
        return resultado
    }
}
