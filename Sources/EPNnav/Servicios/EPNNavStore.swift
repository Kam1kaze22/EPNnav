import Foundation
import Observation

/// Lugares de una misma facultad, listos para mostrar en secciones.
struct GrupoFacultad: Identifiable {
    /// La facultad hace de identificador: no se repite en la lista.
    let id: String
    let lugares: [LugarEPN]

    var facultad: String { id }
}

/// Store gestor del Mock-CRUD de EPN Nav.
///
/// **Por qué no SwiftData:** la macro `@Model` no compila con xtool en Linux
/// (el plugin de macros solo existe para macOS). Ver `DECISIONES.md`.
///
/// Los datos viven en memoria a propósito: el taller pide un Mock-CRUD sin
/// base de datos real.
@Observable
final class EPNNavStore {
    /// Lugares del campus. La vista se actualiza sola al mutar el arreglo.
    private(set) var lugares: [LugarEPN]

    /// Identificadores de los lugares que el usuario guardó.
    private(set) var guardados: Set<UUID>

    init(
        lugares: [LugarEPN] = EPNNavStore.ejemplos,
        guardados: Set<UUID> = EPNNavStore.guardadosEjemplo
    ) {
        self.lugares = lugares
        self.guardados = guardados
    }

    // MARK: Mutaciones

    func agregar(_ lugar: LugarEPN) {
        lugares.append(lugar)
    }

    func actualizar(_ lugar: LugarEPN) {
        guard let indice = lugares.firstIndex(where: { $0.id == lugar.id }) else { return }
        lugares[indice] = lugar
    }

    func eliminar(_ lugar: LugarEPN) {
        lugares.removeAll { $0.id == lugar.id }
        guardados.remove(lugar.id)
    }

    // MARK: Guardados

    /// Guarda o quita un lugar de la lista personal.
    func alternarGuardado(_ lugar: LugarEPN) {
        if guardados.contains(lugar.id) {
            guardados.remove(lugar.id)
        } else {
            guardados.insert(lugar.id)
        }
    }

    func esGuardado(_ lugar: LugarEPN) -> Bool {
        guardados.contains(lugar.id)
    }

    /// Lugares guardados, en el orden en que aparecen en el campus.
    var lugaresGuardados: [LugarEPN] {
        lugares.filter { guardados.contains($0.id) }
    }

    // MARK: Consultas

    /// Lugares agrupados por facultad, ordenados alfabéticamente.
    /// Lo usa la vista de usuario final (`ExplorarView`).
    func agrupadosPorFacultad() -> [GrupoFacultad] {
        Dictionary(grouping: lugares) { $0.facultad }
            .map { entrada in
                GrupoFacultad(
                    id: entrada.key,
                    lugares: entrada.value.sorted { $0.nombre < $1.nombre }
                )
            }
            .sorted { $0.facultad < $1.facultad }
    }

    // MARK: Datos de ejemplo

    /// Lugares iniciales para que la demo no arranque vacía.
    static let ejemplos: [LugarEPN] = [
        LugarEPN(
            nombre: "Laboratorio de Computación 3",
            edificio: edificio("Edificio 14"),
            piso: "Piso 2",
            esLaboratorio: true
        ),
        LugarEPN(
            nombre: "Biblioteca General",
            edificio: edificio("Edificio Central"),
            piso: "PB",
            esLaboratorio: false
        ),
        LugarEPN(
            nombre: "Decanato de Ingeniería Electrónica",
            edificio: edificio("Edificio 5"),
            piso: "Piso 1",
            esLaboratorio: false
        ),
        LugarEPN(
            nombre: "Laboratorio de Redes",
            edificio: edificio("Edificio 11"),
            piso: "Piso 3",
            esLaboratorio: true
        ),
        LugarEPN(
            nombre: "Secretaría de Ingeniería de Sistemas",
            edificio: edificio("Edificio 11"),
            piso: "Piso 2",
            esLaboratorio: false
        ),
    ]

    /// Dos lugares guardados al arrancar, para que la pestaña Guardados
    /// muestre contenido desde la primera ejecución.
    static var guardadosEjemplo: Set<UUID> {
        Set(ejemplos.prefix(2).map(\.id))
    }

    /// Busca un edificio por nombre, con `Edificio 14` como respaldo.
    private static func edificio(_ id: String) -> EdificioEPN {
        EdificioEPN.todos.first { $0.id == id } ?? EdificioEPN.predeterminado
    }
}
