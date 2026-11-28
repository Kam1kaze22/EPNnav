# EPNnav — instrucciones para el agente

Aplicación iOS de **navegación indoor del campus de la EPN**. Implementa el
Mock-CRUD del Taller 05: listado de aulas y laboratorios, formulario de alta y
edición, y eliminación con confirmación nativa y aviso tipo Toast.
El alcance completo está en `SPEC.md`.

App iOS escrita en **SwiftUI**, compilada con **xtool** dentro de **WSL 2 (Ubuntu 24.04)**
y firmada con una Apple ID **gratuita**.

## Qué es este proyecto

- Es un paquete **SwiftPM**, no un `.xcodeproj`. No intentes abrir ni generar Xcode.
- La UI se escribe 100 % en SwiftUI. No hay Storyboards ni editor visual.
- El punto de entrada es `Sources/EPNnav/EPNnavApp.swift`.
- `xtool.yml` contiene el `bundleID` (`com.justin.EPNnav`). No lo cambies sin avisar:
  cambiarlo crea una app **distinta** en el iPhone y consume uno de los 10 App IDs
  semanales de la cuenta gratuita.

## Estructura

```
Sources/EPNnav/
├── EPNnavApp.swift
├── ContentView.swift              TabView: Explorar + Guardados + Reportar
├── Modelos/
│   ├── LugarEPN.swift             lugar con edificio, piso y tipo
│   ├── EdificioEPN.swift          edificio → facultad
│   └── MapaCampus.swift           plano esquemático, ruta y pasos
├── Servicios/
│   ├── EPNNavStore.swift          @Observable, datos y guardados en memoria
│   └── AvisoToast.swift           estado del banner tipo Toast
└── Vistas/
    ├── ExplorarView.swift         mapa + búsqueda + piso + tarjeta de ruta
    ├── MapaCampusView.swift       Canvas, edificios, pin y gestos
    ├── TarjetaRutaView.swift      resumen de ruta + Iniciar navegación
    ├── NavegacionView.swift       pasos, progreso y llegada
    ├── GuardadosView.swift        lugares guardados
    ├── ReportarView.swift         formulario de incidencias
    ├── DetalleLugarView.swift     ficha de consulta
    ├── ListaLugaresView.swift     CRUD + FAB + confirmación (hoja de perfil)
    ├── FilaLugarView.swift        tarjeta de la fila
    ├── FormularioLugarView.swift  Create / Update
    └── ToastBannerView.swift      banner flotante
```

El CRUD del taller se abre desde el **icono de perfil** de Explorar. El mapa es
un **prototipo esquemático** (coordenadas normalizadas, no GPS); la interfaz lo
declara con «Ruta de ejemplo».

## Cómo compilar

Desde la terminal de WSL, dentro del proyecto:

```bash
# cargar el toolchain (los shells no interactivos no leen .bashrc)
. "$HOME/.local/share/swiftly/env.sh"
export PATH="$HOME/.local/bin:$PATH"

# el iPhone llega por el relay TCP de Windows
export USBMUXD_SOCKET_ADDRESS="$(ip route list default | awk '{print $3}'):27015"

xtool dev
```

Desde Windows equivale a:

```powershell
.\iniciar.cmd -Proyecto EPNnav
```

**Nunca compiles en `/mnt/c/...`**: OneDrive + NTFS es lentísimo y rompe rutas de SwiftPM.
El proyecto debe vivir en `~/ios/EPNnav`.

## Reglas del entorno (importantes)

1. **`xtool launch` NO funciona** en iOS 17+ (bug xtool#44: libimobiledevice no soporta
   RemoteXPC). La app se abre **tocando su icono en el iPhone**.
2. **No hay simulador.** Todo se prueba en el iPhone físico.
3. **No hay hot reload.** Tras cada cambio hay que recompilar (`xtool dev`) y reabrir la app.
4. La app firmada **caduca a los 7 días**. Si deja de abrir, recompilar.
5. El bundle real en el dispositivo lleva el prefijo del equipo: `XTL-<TeamID>.com.justin.EPNnav`.
6. Antes de compilar, el iPhone debe estar conectado por USB y **desbloqueado**.
7. **No uses SwiftData**: `@Model` no compila aquí (el plugin de macros solo existe para
   macOS). Persistencia con un almacén propio sobre JSON.
8. **Los widgets no son posibles**: requieren un target de extensión y xtool solo admite uno.
9. **Máximo 3 apps instaladas** a la vez con la cuenta gratuita.

## Cómo verificar un cambio

No basta con que compile: hay que instalar y comprobar en el dispositivo.

```bash
xtool dev         # debe llegar a [Verifying] 100% sin errores
```

Luego se pide al usuario que abra la app desde el icono y describa lo que ve.

## Convenciones

- Swift 6, SwiftUI moderno: `@State`, `@Observable`, `NavigationStack`.
- Vistas pequeñas y en archivos separados bajo `Sources/EPNnav/`.
- Comentarios, nombres de tipos de UI y documentación **en español**.
- Sin dependencias externas salvo que se pida explícitamente.
- **Sin persistencia por ahora**: el taller pide un Mock-CRUD con datos en
  memoria (`EPNNavStore`). No añadas JSON ni SwiftData sin pedirlo.
- Las vistas se separan en `Modelos/`, `Servicios/` y `Vistas/`.
- Componentes base de SwiftUI: nada de librerías de UI de terceros.

## Referencias del entorno

- Guía completa: `C:\Users\Justin\OneDrive\Documentos\Ios\GUIA-XTOOL.md`
- Arranque diario: `C:\Users\Justin\OneDrive\Documentos\Ios\ARRANQUE.md`
