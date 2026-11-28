import Foundation

/// Edificio del campus. Cada edificio alberga una facultad o una unidad.
///
/// El mapeo edificio → facultad es **de ejemplo** para el mock del taller.
/// Si necesitas precisión, ajústalo con el plano oficial de la EPN: solo hay
/// que editar `todos`.
struct EdificioEPN: Identifiable, Hashable {
    /// Nombre visible del edificio, por ejemplo `Edificio 14`.
    let id: String
    /// Facultad o unidad que aloja, por ejemplo `Facultad de Ingeniería de Sistemas`.
    let facultad: String
    /// Versión corta para los selectores y las filas.
    let facultadCorta: String

    /// Texto que se muestra en los selectores: `Edificio 14 · Sistemas`.
    var etiqueta: String {
        "\(id) · \(facultadCorta)"
    }

    /// Todos los edificios que ofrece la app.
    static let todos: [EdificioEPN] = [
        EdificioEPN(id: "Edificio 1", facultad: "Facultad de Ciencias", facultadCorta: "Ciencias"),
        EdificioEPN(id: "Edificio 2", facultad: "Facultad de Ciencias Administrativas", facultadCorta: "Administrativas"),
        EdificioEPN(id: "Edificio 3", facultad: "Facultad de Ingeniería Civil y Ambiental", facultadCorta: "Civil y Ambiental"),
        EdificioEPN(id: "Edificio 4", facultad: "Facultad de Ingeniería Mecánica", facultadCorta: "Mecánica"),
        EdificioEPN(id: "Edificio 5", facultad: "Facultad de Ingeniería Eléctrica y Electrónica", facultadCorta: "Eléctrica"),
        EdificioEPN(id: "Edificio 6", facultad: "Facultad de Ingeniería Química y Agroindustria", facultadCorta: "Química"),
        EdificioEPN(id: "Edificio 7", facultad: "Escuela de Formación de Tecnólogos (ESFOT)", facultadCorta: "ESFOT"),
        EdificioEPN(id: "Edificio 8", facultad: "Facultad de Geología y Minas", facultadCorta: "Geología"),
        EdificioEPN(id: "Edificio 9", facultad: "Facultad de Ciencias Sociales y Humanas", facultadCorta: "Sociales"),
        EdificioEPN(id: "Edificio 10", facultad: "Centro de Idiomas", facultadCorta: "Idiomas"),
        EdificioEPN(id: "Edificio 11", facultad: "Facultad de Ingeniería de Sistemas", facultadCorta: "Sistemas"),
        EdificioEPN(id: "Edificio 12", facultad: "Decanatos y Administración", facultadCorta: "Decanatos"),
        EdificioEPN(id: "Edificio 13", facultad: "Aulas Generales", facultadCorta: "Aulas"),
        EdificioEPN(id: "Edificio 14", facultad: "Laboratorios de Computación", facultadCorta: "Laboratorios"),
        EdificioEPN(id: "Edificio 15", facultad: "Investigación y Posgrados", facultadCorta: "Posgrados"),
        EdificioEPN(id: "Edificio 16", facultad: "Auditorio y Servicios", facultadCorta: "Auditorio"),
        EdificioEPN(id: "Edificio Central", facultad: "Biblioteca y Admisiones", facultadCorta: "Central"),
    ]

    /// Edificio que se propone al crear un lugar.
    static var predeterminado: EdificioEPN {
        todos.first { $0.id == "Edificio 14" } ?? todos[0]
    }
}
