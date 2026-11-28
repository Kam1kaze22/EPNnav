# Decisiones técnicas — EPN Nav

Registro de las decisiones que se apartan de un proyecto iOS «de libro», con el
motivo. Sirve de base para la sección de diseño del informe del Taller 05.

---

## 1. Sin SwiftData: store en memoria con `@Observable`

La macro `@Model` de SwiftData **no compila** en este entorno:

```
error: external macro implementation type 'SwiftDataMacros.PersistentModelMacro'
could not be found for macro 'Model()'; plugin for module 'SwiftDataMacros' not found
```

El SDK incluye SwiftData, pero su plugin de macros solo se distribuye compilado
para **macOS**. xtool compila en Linux y no puede cargarlo.

Además, el Taller 05 pide explícitamente un **Mock-CRUD sin base de datos real**.
Por eso `EPNNavStore` guarda los lugares en un arreglo en memoria. Si algún día
se necesita persistencia, el cambio está aislado en el store: las vistas no
saben de dónde vienen los datos.

---

## 2. Un solo formulario para Create y Update

`FormularioLugarView` recibe `lugarParaEditar: LugarEPN?`:

- `nil` → crea un lugar nuevo.
- con datos → actualiza el existente conservando su `id`.

Ventaja: una sola vista que mantener, y el usuario ve el mismo formulario en los
dos flujos. Es el patrón que usa la propia app de Contactos de iOS.

---

## 3. `@Observable` en vez de `ObservableObject`

`@Observable` (iOS 17) rastrea solo las propiedades que cada vista lee. Evita
`@Published`, `@StateObject` y las suscripciones manuales de Combine. Es el
equivalente moderno del `ViewModel` de MVVM.

`AvisoToast` es un segundo estado observable, separado del store: **el aviso es
estado de interfaz, no dato del dominio**. Mezclarlos obligaría a que el store
supiera de animaciones.

---

## 4. El Toast es un banner propio

iOS no tiene `Toast`. Se implementa como overlay en el `ZStack` raíz:

- `AvisoToast` decide cuándo hay mensaje y lo borra a los 2 segundos.
- `ToastBannerView` lo dibuja con material translúcido, sombra y forma de cápsula.
- La transición la anima SwiftUI (`.move` + `.opacity`).

Detalle académico: al ser una vista de la app, **sí aparece en la jerarquía de
vistas**, a diferencia del `Toast` de Android, que vive en una ventana del
sistema. Ver `DOCUMENTACION-TALLER05.md`.

---

## 5. Confirmación de borrado nativa

`.confirmationDialog` se traduce a `UIAlertController`, presentado por UIKit.
Se usa en dos puntos (pulsación larga y swipe) pero con **un solo estado**
(`lugarAEliminar` + `confirmarEliminacion`), para que ambos caminos muestren el
mismo diálogo.

La pulsación larga se registra con `.contextMenu` (ver sección 11): un
`LongPressGesture` simultáneo competía con el arrastre y bloqueaba el scroll de
la `List`.

---

## 6. Datos de ejemplo en el store

`EPNNavStore.ejemplos` arranca con cinco lugares reales del campus. Sin ellos
la primera impresión de la app es una pantalla vacía, que no permite demostrar
el CRUD en el video.

---

## 7. Roles sobre el mismo store

El taller pide un **CRUD administrativo**, pero una app de navegación la usa
sobre todo el **usuario final**. En vez de elegir uno, la app expone las dos
capas sobre el mismo `EPNNavStore`:

| Capa | Vista | Acceso al store |
|---|---|---|
| Explorar / Guardados / Reportar | `ExplorarView`, `GuardadosView`, `ReportarView` | Lectura (`lugares`, `guardados`) y guardados; los reportes no tocan el store |
| Administrar (hoja de perfil) | `ListaLugaresView` + `FormularioLugarView` | Lectura y escritura (`agregar`, `actualizar`, `eliminar`) |

Ventajas:

1. **Demuestra la capa de presentación por rol**, que es lo que diferencia una
   app real de un ejercicio de CRUD.
2. **El cambio del admin se ve al instante en el mapa y la búsqueda**, porque
   ambas capas observan el mismo `EPNNavStore`.
3. La pantalla de usuario **no recibe los métodos de escritura**: el aislamiento
   es por diseño de la vista, no por confianza.

En producción, la hoja de administración se ocultaría tras un login con rol de
administrador. Aquí queda abierta a propósito para la demo.

---

## 8. Edificio y facultad

El modelo pasó de `bloque: String` a `edificio: EdificioEPN`. Cada edificio
declara su facultad, así que el lugar **hereda** la facultad y no hay que
escribirla dos veces:

```swift
struct EdificioEPN {
    let id: String            // "Edificio 14"
    let facultad: String      // "Laboratorios de Computación"
    let facultadCorta: String // "Laboratorios"
}
```

El mapeo es de ejemplo (`Modelos/EdificioEPN.swift`), pensado para que el mock
se vea completo. Si el docente pide el plano oficial, se corrige esa única
lista y toda la app queda consistente.

---

## 9. Mapa esquemático en lugar de MapKit

El mockup mostraba un mapa tipo Google Maps. Se eligió un **plano esquemático**
dibujado con `Canvas` y coordenadas normalizadas 0...1 en vez de MapKit:

| Opción | Por qué se descartó / eligió |
|---|---|
| MapKit con coordenadas GPS | Habría que inventar latitud/longitud del campus y de cada edificio; el mock se vería «real» pero sería falso |
| Imagen del plano oficial | No hay una imagen con derechos claros ni coordenadas de los edificios |
| **Plano esquemático normalizado** | Se ve como un mapa, la ruta es coherente y se sustituye después sin tocar las vistas |

`Modelos/MapaCampus.swift` concentra la geometría: bloques, pasillos, plaza,
árboles, ruta y pasos. `Vistas/MapaCampusView.swift` solo dibuja. Cuando haya
plano real, se cambia el modelo por MapKit y las vistas conservan su estructura.

La distancia y los minutos son aproximados: se calculan con un ancho de campus
de 360 m y una velocidad de 80 m/min. La interfaz lo declara con «Ruta de
ejemplo» para no presentar el prototipo como navegación real.

---

## 10. Tres pestañas de producto y el CRUD en una hoja

La app pasó de dos pestañas (Explorar/Administrar) a tres pestañas de producto
(Explorar/Guardados/Reportar) con el CRUD detrás del icono de perfil. Motivos:

1. **Fidelidad al mockup:** el usuario final ve mapa, búsqueda, piso, ruta y
   guardados; no ve un panel de administración.
2. **El taller sigue evaluable:** el CRUD está a un toque, en una hoja modal,
   con el mismo `EPNNavStore`.
3. **Separación por rol:** `ExplorarView` no recibe los métodos de escritura;
   la hoja de administración es la única que muta los datos.

En producción, el icono de perfil pediría autenticación y mostraría la hoja solo
a administradores. Aquí queda abierta para la demo académica.

---

## 11. Menú contextual en vez de `LongPressGesture` sobre la fila

La primera versión del listado usaba
`.simultaneousGesture(LongPressGesture(minimumDuration: 0.45))` en cada fila.
Con varias ubicaciones, ese gesto competía con el arrastre del `List` y la lista
dejaba de desplazarse: el usuario solo veía las primeras filas.

Se reemplazó por `.contextMenu` nativo, que reconoce la pulsación larga sin
bloquear el scroll de `UIScrollView`:

- Pulsación larga → menú **Editar / Eliminar**.
- Toque → formulario precargado (Update).
- Deslizar a la izquierda → acción **Eliminar**.
- Tanto el menú como el deslizamiento abren la misma confirmación nativa antes
  de borrar.

Es además el patrón que usan Notas, Contactos y Archivos en iOS.
