import Foundation

/// Punto de interés del campus: aula, laboratorio, oficina o servicio.
///
/// Es un `struct` con identidad propia (`id`) para que SwiftUI pueda animar
/// la lista y para que editar un lugar no lo duplique.
struct LugarEPN: Identifiable, Equatable, Hashable {
    let id: UUID
    var nombre: String
    var edificio: EdificioEPN
    var piso: String
    var esLaboratorio: Bool

    init(
        id: UUID = UUID(),
        nombre: String,
        edificio: EdificioEPN,
        piso: String,
        esLaboratorio: Bool = false
    ) {
        self.id = id
        self.nombre = nombre
        self.edificio = edificio
        self.piso = piso
        self.esLaboratorio = esLaboratorio
    }

    /// Icono según el tipo de lugar.
    var simbolo: String {
        esLaboratorio ? "desktopcomputer" : "mappin.and.ellipse"
    }

    /// Facultad que aloja el lugar, heredada del edificio.
    var facultad: String {
        edificio.facultad
    }

    /// Texto secundario corto: `Edificio 14 · Piso 2`.
    var ubicacion: String {
        "\(edificio.id) · \(piso)"
    }

    /// Piso en formato corto para el selector del mapa: `PB`, `1`, `2`…
    var pisoCorto: String {
        piso.replacingOccurrences(of: "Piso ", with: "")
    }

    /// Etiqueta corta que se muestra como distintivo en la lista.
    var etiqueta: String {
        esLaboratorio ? "Laboratorio" : "Aula / Servicio"
    }
}
