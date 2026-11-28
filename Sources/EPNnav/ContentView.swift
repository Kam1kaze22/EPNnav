import SwiftUI

/// Raíz de la app: las tres pestañas del mockup.
///
/// - **Explorar** → mapa, búsqueda y ruta (usuario final).
/// - **Guardados** → lugares marcados con el bookmark.
/// - **Reportar** → formulario de incidencias (simulado).
///
/// El Mock-CRUD del Taller 05 se abre desde el icono de perfil de Explorar.
/// Así la app se ve como un producto de navegación y el CRUD sigue disponible
/// para la evaluación.
struct ContentView: View {
    @State private var store = EPNNavStore()
    @State private var toast = AvisoToast()
    @State private var pestana = 0
    @State private var destino: LugarEPN?

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $pestana) {
                ExplorarView(store: store, toast: toast, destino: $destino)
                    .tabItem {
                        Label("Explorar", systemImage: "map")
                    }
                    .tag(0)

                GuardadosView(store: store) { lugar in
                    destino = lugar
                    pestana = 0
                }
                .tabItem {
                    Label("Guardados", systemImage: "bookmark")
                }
                .tag(1)

                ReportarView(toast: toast)
                    .tabItem {
                        Label("Reportar", systemImage: "exclamationmark.bubble")
                    }
                    .tag(2)
            }

            if let mensaje = toast.mensaje {
                ToastBannerView(mensaje: mensaje)
                    .padding(.horizontal, 24)
                    .padding(.bottom, destino == nil ? 96 : 280)
                    .transition(
                        .move(edge: .bottom).combined(with: .opacity)
                    )
            }
        }
        .animation(.spring(duration: 0.35), value: toast.mensaje)
    }
}
