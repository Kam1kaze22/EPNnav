import Observation
import SwiftUI

/// Estado del banner flotante que imita el *Toast* de Android.
///
/// iOS **no tiene un Toast nativo**. El patrón equivalente es un overlay
/// animado sobre el `ZStack` principal. Ver `DOCUMENTACION-TALLER05.md`.
@Observable
final class AvisoToast {
    private(set) var mensaje: String?

    private var tareaDeCierre: Task<Void, Never>?

    /// Muestra el banner y lo oculta solo después de `duracion` segundos.
    @MainActor
    func mostrar(_ texto: String, duracion: Double = 2.0) {
        tareaDeCierre?.cancel()

        withAnimation(.spring(duration: 0.3)) {
            mensaje = texto
        }

        tareaDeCierre = Task { @MainActor in
            try? await Task.sleep(for: .seconds(duracion))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                self.mensaje = nil
            }
        }
    }

    /// Oculta el banner de inmediato (por ejemplo al empezar otra acción).
    @MainActor
    func ocultar() {
        tareaDeCierre?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            mensaje = nil
        }
    }
}
