# Taller 05 — Arquitectura de componentes visuales (caso SwiftUI / EPN Nav)

Documento de apoyo para el informe y el video. Explica **qué se implementó**,
**cómo lo renderiza iOS** y **en qué se diferencia** de las cinco tecnologías
del enunciado original.

---

## 1. Qué se implementó

| Requisito del taller | Implementación en EPNnav | Archivo |
|---|---|---|
| Listado (Read) con imagen, título y subtítulo | `List` + tarjeta con icono SF Symbol, nombre, facultad y «Edificio · Piso» | `Vistas/ListaLugaresView.swift`, `Vistas/FilaLugarView.swift` |
| Formulario (Create/Update) con inputs, selectores y switches | `Form` con `TextField`, dos `Picker` y un `Toggle` | `Vistas/FormularioLugarView.swift` |
| Create desde botón flotante | FAB circular con `+` superpuesto al `List` | `Vistas/ListaLugaresView.swift` |
| Update al tocar el ítem | Misma hoja, precargada con los datos del lugar | `Vistas/FormularioLugarView.swift` |
| Delete con confirmación | `.confirmationDialog` (pulsación larga y swipe) | `Vistas/ListaLugaresView.swift` |
| Feedback de éxito | Banner flotante tipo Toast, 2 s, con animación | `Servicios/AvisoToast.swift`, `Vistas/ToastBannerView.swift` |
| Estado reactivo | `@Observable` + `@State` (sin Combine ni `ObservableObject`) | `Servicios/EPNNavStore.swift` |
| **Pantalla de usuario final** | Mapa esquemático + búsqueda + selector de piso + tarjeta de ruta | `Vistas/ExplorarView.swift`, `Vistas/MapaCampusView.swift`, `Vistas/TarjetaRutaView.swift` |
| **Navegación paso a paso** | `fullScreenCover` con pasos, progreso y llegada | `Vistas/NavegacionView.swift` |
| **Guardados y reportes** | Bookmarks sobre el store + formulario simulado | `Vistas/GuardadosView.swift`, `Vistas/ReportarView.swift` |

El CRUD se abre desde el **icono de perfil** de Explorar. La app se ve como un
producto de navegación; la parte administrativa queda como una hoja aparte.

---

## 2. Matriz del taller traducida a SwiftUI

| Elemento | Android (referencia) | SwiftUI (esta app) | Qué usa por debajo |
|---|---|---|---|
| Lista | `RecyclerView` | `List` + `ForEach` | `UICollectionView` con celdas reutilizadas |
| Inputs | `EditText` | `TextField`, `Picker`, `Toggle` | `UITextField`, `UIPickerView`/menú, `UISwitch` |
| Diálogo | `AlertDialog` | `.confirmationDialog` | `UIAlertController` (estilo *action sheet*) |
| Feedback | `Toast.makeText()` | Banner propio en `ZStack` | Vistas SwiftUI normales (no hay API del sistema) |
| Navegación modal | `Intent` / `DialogFragment` | `.sheet` | `UIPresentationController` |
| Botón flotante | `FloatingActionButton` | `Button` circular en overlay | `UIButton` dibujado por SwiftUI |
| Mapa | `GoogleMap` / `MapView` | `Canvas` + formas SwiftUI | Core Graphics / `CALayer`, sin SDK de mapas |
| Ruta | `Polyline` | `Path` punteado con `StrokeStyle` | Core Graphics |
| Zoom y arrastre | `ScaleGestureDetector` | `MagnifyGesture` + `DragGesture` | `UIGestureRecognizer` |

---

## 3. Jerarquía de renderizado: la diferencia central

El taller pide observar el árbol nativo de cada tecnología. Esta es la
comparación conceptual:

### React Native — puente hacia vistas nativas

```
JSX  →  bridge (JSI/Fabric)  →  android.view.ViewGroup
                                 ├── android.widget.TextView
                                 ├── android.widget.ImageView
                                 └── android.widget.Button
```

En el *Layout Inspector* se ven **clases de Android reales**. Cada componente
JSX tiene un equivalente nativo. El coste está en el puente y en la
serialización de props.

### .NET MAUI — handlers

```
XAML  →  Handler  →  MaterialButton / AppCompatTextView
```

Mismo principio que RN, pero el mapeo es explícito: cada control de MAUI tiene
un `Handler` que crea y configura el control nativo. De ahí que el taller pida
`#if ANDROID` para el Toast: MAUI no lo abstrae.

### Flutter — motor propio

```
Dart  →  Skia / Impeller  →  un único FlutterView (SurfaceView)
```

En el *Layout Inspector* **no** hay `TextView` ni `Button`: hay una sola
superficie que Flutter pinta píxel a píxel. Toda la jerarquía vive dentro del
motor. Por eso el Toast requiere un `MethodChannel`: el sistema operativo no
sabe que existen esos «botones».

### Kotlin Multiplatform + Compose — composición nativa

```
@Composable  →  motor de composición  →  nodos de Compose  →  Canvas de Android
```

Compose no usa `View` clásicas: dibuja sobre un `Canvas` propio, pero integrado
en el sistema (accesibilidad, `LocalContext`, `Toast`). Es el punto intermedio
entre «vistas nativas» y «motor propio».

### NativeScript — proxy directo

```
TypeScript  →  puente directo  →  new android.widget.Button(...)
```

No hay capa de abstracción: el código TS instancia clases Java/Kotlin. El árbol
nativo es idéntico al de una app Android escrita a mano.

### SwiftUI — declarativo nativo de iOS

```
View tree (structs)  →  UIKit / CoreAnimation  →  CALayer
```

SwiftUI **no** dibuja en un canvas propio ni cruza un puente: compila el árbol
de vistas a primitivas de UIKit y Core Animation. La consecuencia práctica:

- `List` reutiliza celdas como `UICollectionView` (scroll eficiente).
- Los gestos, la accesibilidad y el modo oscuro los resuelve el sistema.
- **No existe un inspector de jerarquía en Windows/WSL.** El equivalente al
  *Layout Inspector* es el *Debug View Hierarchy* de Xcode, que requiere macOS.
  Ver la sección 6 para cómo evidenciarlo sin Mac.

---

## 4. El caso del Toast: por qué en iOS es un banner

Esta es la parte que más se evalúa, porque revela la diferencia entre «dibujar
dentro de la app» y «pedirle algo al sistema operativo».

| Plataforma | Quién dibuja el aviso | Dónde vive |
|---|---|---|
| Android (`Toast`) | El **sistema** (`WindowManager`) | Ventana aparte, fuera del árbol de la app |
| React Native (`ToastAndroid`) | El sistema, vía API nativa | Igual que Android |
| MAUI | El sistema, vía interop `#if ANDROID` | Igual que Android |
| Flutter (`SnackBar`) | **Flutter**, en su canvas | Dentro del `FlutterView` |
| Flutter (Toast real) | El sistema, vía `MethodChannel` | Ventana del SO |
| NativeScript | El sistema, instanciando `Toast` en TS | Ventana del SO |
| **SwiftUI / iOS** | **La app**, con un overlay animado | Dentro del árbol de la app |

**iOS no tiene `Toast`.** No existe una API equivalente a
`android.widget.Toast`. El patrón aceptado en el ecosistema Apple es:

1. Un `ZStack` en la raíz que superpone el banner a toda la pantalla.
2. Estado `@Observable` (`AvisoToast`) que decide cuándo mostrarlo.
3. `.transition` + `withAnimation` para la entrada y salida.
4. Cierre automático con `Task.sleep`.

Consecuencia técnica que conviene mencionar en el video: **el banner sí aparece
en la jerarquía de vistas de la app** (es una vista SwiftUI más), mientras que
un `Toast` de Android **no** aparece en la jerarquía de la app porque pertenece
a una ventana del sistema. Es exactamente la distinción que pide el taller.

### Diálogo de confirmación

`.confirmationDialog` **no** es un diálogo dibujado por SwiftUI: iOS lo traduce
a `UIAlertController` presentado por UIKit. Es el equivalente nativo del
`AlertDialog` de Android, y por eso aparece fuera del árbol de vistas de la
pantalla que lo invoca.

---

## 5. Decisiones de diseño

### Por qué `@Observable` y no `ObservableObject`

`@Observable` (iOS 17) rastrea únicamente las propiedades que la vista lee, sin
`@Published` ni suscripciones manuales. Es el equivalente moderno de un
`ViewModel` con estado reactivo.

### Por qué no hay persistencia

El taller pide un **Mock-CRUD** con datos hardcoded. `EPNNavStore` mantiene los
lugares en memoria a propósito. Añadir JSON o SwiftData desviaría el ejercicio
(y en este entorno SwiftData no compila: ver `DECISIONES.md`).

### Tres pestañas de producto y el CRUD en la trastienda

El taller evalúa un CRUD administrativo, pero la app que usa un estudiante de la
EPN no es un panel de administración: es un mapa con búsqueda. Por eso la app
expone tres pestañas de producto sobre **el mismo store**:

| Pestaña | Para quién | Qué puede hacer |
|---|---|---|
| **Explorar** | Usuario final | Mapa, buscar, filtrar por piso, trazar ruta y navegar |
| **Guardados** | Usuario final | Ver, quitar y volver a trazar la ruta de sus lugares |
| **Reportar** | Usuario final | Enviar una incidencia (simulada) |

El CRUD del taller se abre desde el **icono de perfil** de Explorar, en una hoja
modal. Sigue usando el mismo `EPNNavStore`, así que un lugar creado en la hoja
aparece de inmediato en el mapa y en la búsqueda.

Esto es **separación por rol en la capa de presentación**: el modelo y el store
son únicos, pero cada vista expone solo las operaciones que su usuario necesita.
`ExplorarView` no recibe los métodos de escritura del store; para administrar hay
que abrir la hoja, que es el equivalente a entrar con otro rol.

### Mapa esquemático, no GPS

El mockup pedía un mapa tipo Google Maps. Para el prototipo se dibujó un
**plano esquemático** en `Canvas` con coordenadas normalizadas (0...1):

- 16 edificios perimetrales + el Central, con un acceso sobre el pasillo.
- Tres pasillos horizontales y tres verticales.
- Plaza verde, árboles y el punto «Tu ubicación».
- Ruta en L por los pasillos, con distancia aproximada y minutos caminando.

No se inventaron coordenadas GPS. Cuando exista el plano oficial, se sustituye
`MapaCampus` por MapKit y las vistas conservan la misma estructura. La interfaz
lo declara con la etiqueta «Ruta de ejemplo».

### Edificio y facultad

El taller habla de «bloque»; en la EPN se dice **edificio**, y cada edificio
aloja una **facultad**. El modelo lo refleja con `EdificioEPN`, que declara la
facultad una sola vez; el lugar la hereda y la muestra como subtítulo en la
lista. Así no hay datos duplicados ni inconsistencias entre pantallas.

### Material Design 3 en iOS

El enunciado evalúa «bordes redondeados, elevación y tipografía» de MD3. En iOS
se aplica **el mismo lenguaje visual con componentes nativos**: tarjetas con
radio 18, sombra suave como elevación, jerarquía tipográfica con
`.headline`/`.subheadline`/`.caption` y un FAB circular con sombra de color.
No se importa ninguna librería: la restricción académica se respeta.

---

## 6. Cómo evidenciar el árbol nativo sin macOS

El *Layout Inspector* de Android Studio no aplica a iOS. Alternativas válidas
para la entrega:

1. **Explicación técnica + capturas de la app** (lo que hace este documento).
2. **Xcode → Debug View Hierarchy**, si algún compañero tiene Mac.
3. **Accessibility Inspector** de macOS sobre el iPhone conectado: muestra la
   jerarquía de elementos accesibles, que en SwiftUI corresponde a las vistas
   reales.
4. **Contraste documentado**: en Flutter el inspector muestra un único
   `FlutterView`; en RN/MAUI, decenas de `android.view.*`. En SwiftUI, el árbol
   se resuelve en `UIView`/`CALayer` del sistema, sin motor intermedio.

Lo evaluable no es la herramienta, sino **entender quién dibuja qué**.
Para el diagrama concreto de EPNnav y un guion listo para el video, ver el
**Anexo A** al final de este documento.

---

## 7. Cómo compilar y probar

```bash
# En WSL
cd ~/ios/EPNnav
. "$HOME/.local/share/swiftly/env.sh"
export PATH="$HOME/.local/bin:$PATH"
export USBMUXD_SOCKET_ADDRESS="$(ip route list default | awk '{print $3}'):27015"
xtool dev
```

Desde Windows:

```powershell
cd C:\Users\Justin\OneDrive\Documentos\Ios
.\iniciar.cmd -Proyecto EPNnav
```

La app **no se abre sola** (bug xtool#44 en iOS 17+): se toca el icono **EPNnav**
en la pantalla de inicio del iPhone.

### Guion de prueba (para el video)

**Usuario final (Explorar):**

1. Abrir la app → mapa del campus con la barra de búsqueda y el selector de piso.
2. Tocar el buscador → aparecen los 5 lugares de ejemplo; escribir «laboratorio» → se filtran.
3. Tocar «Laboratorio de Computación 3» → el mapa resalta el Edificio 14, dibuja la ruta punteada y abre la tarjeta con minutos y metros.
4. Tocar el bookmark → el lugar queda guardado; ir a **Guardados** → aparece ahí.
5. Volver a Explorar, tocar «Iniciar navegación» → avanzar con «Siguiente» hasta «¡Llegaste!» → Finalizar.
6. Cambiar el selector de piso a «2» → solo se destacan los edificios con lugares en ese piso; probar «T» para ver todos.
7. Arrastrar el mapa y hacer zoom; tocar el botón de ubicación → vuelve al encuadre inicial.
8. Pestaña **Reportar** → escribir un detalle → «Enviar reporte» → banner de éxito.

**Administrador (icono de perfil → Administrar):**

9. FAB `+` → crear «Laboratorio de Física» en Edificio 6, Piso 2, laboratorio ON.
10. Cerrar la hoja → el lugar nuevo aparece al buscar «física» y en el mapa.
11. Tocar un lugar en Administrar → cambiar el piso → Guardar.
12. Mantener presionado un lugar → menú contextual → Eliminar → confirmación → banner de éxito.
13. Repetir y pulsar Cancelar → el lugar sigue ahí.
14. Vaciar la lista → estado vacío con el FAB disponible.

---

## 8. Limitaciones del entorno (declararlas en el informe)

| Limitación | Causa | Impacto |
|---|---|---|
| Sin simulador | Windows/WSL no ejecuta iOS Simulator | Pruebas solo en iPhone físico |
| Sin Xcode | No hay macOS | No hay Debug View Hierarchy ni Previews |
| Sin SwiftData | El plugin de macros solo existe para macOS | Store en memoria (suficiente para el taller) |
| Sin hot reload | xtool recompila | Ciclo de prueba más lento |
| Firma de 7 días | Apple ID gratuita | Reinstalar cada semana |
| Un solo target | xtool | Sin widgets ni extensiones |
| Mapa sin GPS | Prototipo esquemático en `Canvas` | Ruta simulada, declarada en la UI como «Ruta de ejemplo» |

---

## Anexo A — Cómo explicar el «árbol nativo» y qué presentar

### A.1 La idea en una frase

El **árbol nativo** es la jerarquía real de vistas que el sistema operativo
crea, mide, dibuja y usa para repartir los toques. El código SwiftUI es el
**plano**; el árbol nativo es la **casa construida** por iOS.

Cada vista tiene un padre y cero o más hijos:

- **Raíz:** la ventana de la app (`UIWindow`).
- **Ramas:** contenedores (`TabView`, `NavigationStack`, `List`, `VStack`).
- **Hojas:** contenido (`Text`, `Image`, formas).

El sistema recorre ese árbol para cuatro tareas:

1. **Layout:** el padre propone un tamaño y los hijos responden.
2. **Dibujo:** cada hoja pinta en una capa (`CALayer`).
3. **Toques:** el *hit-testing* busca la vista que está bajo el dedo.
4. **Accesibilidad:** VoiceOver lee ese mismo árbol.

### A.2 El árbol de EPNnav en la pantalla Administrar

```
UIWindow
├── UIHostingController (ContentView)
│   └── TabView ..................... UITabBarController
│       └── ExplorarView ............ mapa + búsqueda
│
└── UIPresentationController (hoja modal)
    └── UIHostingController (ListaLugaresView)
        └── NavigationStack ......... UINavigationController
            └── List ................ UICollectionView
                ├── Section (cabecera: «N lugares registrados»)
                └── FilaLugarView ... celda reutilizable
                    └── HStack
                        ├── Image (SF Symbol)
                        └── VStack
                            ├── Text (nombre)
                            ├── Text (facultad)
                            └── Text (edificio · piso)

Overlays de la misma hoja:
├── FAB «+» ......................... Button de SwiftUI (ZStack)
└── ToastBannerView ................. vista SwiftUI dentro del árbol
```

Y en la pantalla del usuario final:

```
TabView
└── ExplorarView
    ├── MapaCampusView ............... Canvas → Core Graphics / CALayer
    ├── barraSuperior ................ TextField → UITextField
    ├── panelResultados .............. botones SwiftUI
    ├── selectorPiso ................. botones SwiftUI
    └── TarjetaRutaView .............. tarjeta + botones SwiftUI
```

Dos casos que conviene separar:

| Elemento | ¿Dónde vive? | Quién lo dibuja |
|---|---|---|
| Toast de éxito | Dentro del árbol de la app (`ZStack`) | SwiftUI |
| `.confirmationDialog` | Fuera del árbol de la pantalla | UIKit (`UIAlertController`) |
| `.sheet` | Ventana modal sobre la pantalla | UIKit (`UIPresentationController`) |

> **Nota honesta:** las equivalencias con clases de UIKit son de
> implementación; Apple no garantiza que sean idénticas en todas las versiones
> de iOS. Lo que importa —y sí es estable— es que el render lo hace el sistema,
> no un motor gráfico externo.

### A.3 Las cuatro evidencias para el video

1. **Swipe en una fila** → acción nativa de `UICollectionView`.
2. **Pulsación larga** → menú contextual nativo (`UIContextMenuInteraction`).
3. **Eliminar** → `.confirmationDialog` se ve como una hoja de UIKit, no como
   un dibujo de la pantalla.
4. **Toast** → el banner sí está dentro del árbol (es una vista SwiftUI);
   compáralo con el `Toast` de Android, que el sistema dibuja en otra ventana.

Prueba extra sin Mac: activa **VoiceOver** y recorre la app. Escucha
«Administrar lugares», «Agregar lugar», etc. Eso demuestra que el sistema
conoce el árbol de accesibilidad, algo que no ocurre igual en un motor propio.

### A.4 Guion de 60–90 segundos

> «En SwiftUI yo escribo estructuras que describen la interfaz. iOS toma esa
> descripción y construye su árbol nativo: el `TabView` se apoya en un
> `UITabBarController`, el `NavigationStack` en un `UINavigationController`, la
> `List` en un `UICollectionView`, y cada fila es una celda reutilizable. Ese
> árbol es el que mide, dibuja y reparte los toques. Por eso el swipe, el menú
> contextual y el diálogo de confirmación se sienten como iOS: son componentes
> del sistema. El caso especial es el aviso de éxito: iOS no tiene `Toast`, así
> que lo dibujo como una vista más dentro de un `ZStack`. En Android, en cambio,
> el `Toast` lo dibuja el sistema en una ventana aparte, fuera del árbol de la
> app. Esa diferencia —quién dibuja qué— es la que quería mostrar.»

### A.5 La limitación, dicha con naturalidad

> «En Windows/WSL no tengo Xcode, así que no puedo abrir el *Debug View
> Hierarchy*. Lo que presento es el árbol conceptual y las evidencias de
> comportamiento: gestos nativos, diálogo de UIKit y accesibilidad. En una Mac
> se vería el mismo árbol en el inspector de Xcode.»
