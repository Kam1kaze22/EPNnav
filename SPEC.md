# Especificación — EPNnav

Sistema de navegación indoor para el campus de la Escuela Politécnica Nacional.
Este documento describe el alcance del **Taller 05** de la materia Aplicaciones
Móviles: un Mock-CRUD de puntos de interés del campus, presentado dentro de una
app de navegación.

## 1. Visión general

EPNnav permite **buscar un lugar del campus y ver cómo llegar** desde el iPhone.
La app se organiza como un producto de navegación con tres pestañas:

| Pestaña | Para quién | Qué hace |
|---|---|---|
| **Explorar** | Usuario final | Mapa, búsqueda, selector de piso, ruta y navegación |
| **Guardados** | Usuario final | Lugares marcados con el bookmark |
| **Reportar** | Usuario final | Reporte simulado de incidencias |

El **Mock-CRUD del taller** (crear, editar y eliminar lugares) se abre desde el
icono de perfil de Explorar. Así la pantalla principal se ve como el mockup y el
CRUD sigue disponible para la evaluación.

> **El mapa es un prototipo esquemático.** No usa GPS ni coordenadas reales:
> dibuja el campus en un espacio normalizado 0...1 y calcula la ruta por una red
> de pasillos. En una versión real se sustituye por MapKit y el plano indoor.

## 2. Modelo de datos

Cada lugar pertenece a un **edificio**, y cada edificio aloja una **facultad**
o unidad del campus:

```
LugarEPN
├── nombre        "Laboratorio de Computación 3"
├── edificio      Edificio 14
│   └── facultad  "Laboratorios de Computación"
├── piso          "Piso 2"
└── esLaboratorio true
```

El mapeo edificio → facultad está en `Modelos/EdificioEPN.swift` y es **de
ejemplo** para el mock. Se ajusta editando una sola lista.

El layout del mapa vive en `Modelos/MapaCampus.swift`:

- `bloques`: 16 edificios perimetrales + el Central, con rectángulo y acceso.
- `caminos`: tres pasillos horizontales y tres verticales.
- `plaza`, `arboles`: decoración del plano.
- `ruta(hasta:)`: trazado por pasillos desde la entrada sur.
- `pasos(ruta:destino:)`: indicaciones para la pantalla de navegación.

## 3. Funcionalidades

### Explorar — mapa y búsqueda

- **Mapa esquemático** del campus con edificios, pasillos, áreas verdes y
  árboles.
- **Punto «Tu ubicación»** en la entrada sur, con animación de pulso.
- **Buscador** por nombre, facultad, edificio o piso. Los resultados aparecen en
  una tarjeta flotante bajo la barra.
- **Selector de piso** (`T`, `PB`, `1`…`5`): filtra los resultados y marca con
  un punto azul los edificios que tienen lugares en ese piso.
- Tocar un edificio del mapa selecciona su primer lugar; si no tiene lugares,
  muestra un aviso.
- El mapa se puede **arrastrar y hacer zoom** con gestos; el botón de ubicación
  restaura la vista.

### Ruta y navegación

- Al elegir un lugar aparece la **tarjeta de ruta** con nombre, facultad,
  edificio, piso, distancia aproximada y minutos caminando.
- La ruta se dibuja como una **línea punteada azul** sobre los pasillos.
- El destino se marca con un **pin rojo** y el edificio se resalta en azul.
- **Iniciar navegación** abre una pantalla paso a paso con:
  - Instrucción actual, icono de dirección y distancia del tramo.
  - Barra de progreso y lista de próximos pasos.
  - Botones «Anterior» / «Siguiente» y estado final «¡Llegaste!».
- La tarjeta permite **guardar** el lugar o **cerrar** la ruta.

### Guardados

- Lista de lugares marcados con el bookmark.
- Swipe para quitar un guardado.
- Tocar un guardado abre su ficha con **Cómo llegar** y **Quitar de guardados**.
- «Cómo llegar» vuelve a Explorar con la ruta trazada.

### Reportar

- Formulario con tipo de incidencia, lugar opcional y detalle.
- Envío simulado: limpia el formulario y muestra el banner de éxito.
- No hay backend ni envío real.

### Read — Listado (administración)

- Se abre desde el **icono de perfil** de Explorar.
- Lista de lugares con **icono, nombre, facultad y ubicación** (edificio y piso).
- Distintivo visual para laboratorios frente a aulas/servicios.
- Contador de lugares y pista de interacción en la cabecera.

### Create — Alta

- Botón flotante (**FAB**) con `+` en la esquina inferior derecha.
- Formulario modal con:
  - Campo de texto para el nombre (obligatorio).
  - Selector de **edificio** (muestra también su facultad).
  - Selector de **piso**.
  - **Switch** «Es laboratorio / taller».
- Al elegir el edificio, el formulario muestra la facultad que aloja.

### Update — Edición

- Tocar un elemento de la lista abre el mismo formulario **precargado**.
- El título del formulario cambia a «Editar lugar».

### Delete — Baja

- **Pulsación larga** sobre un elemento → hoja de confirmación nativa
  (`.confirmationDialog`, que invoca `UIAlertController`).
- Acción destructiva por *swipe* que dispara la misma confirmación.
- Tras confirmar: el elemento desaparece con animación y aparece un
  **banner flotante tipo Toast** durante 2 segundos.

## 4. Requisitos no funcionales

- **Sin base de datos:** los datos viven en memoria (`EPNNavStore` con
  `@Observable`). El taller lo permite explícitamente.
- **Sin librerías externas de UI:** solo componentes base de SwiftUI.
- **Español** en toda la interfaz y los comentarios.
- **iOS 17+**, Swift 6, compilado con xtool sobre WSL 2.
- **Mapa sin GPS:** el plano es esquemático y la ruta es una simulación
  declarada en la interfaz («Ruta de ejemplo»).

## 5. Fuera de alcance

- MapKit, GPS, brújula o posicionamiento indoor real.
- Plano oficial del campus y coordenadas verdaderas.
- Persistencia entre ejecuciones (JSON, SwiftData, Core Data).
- Autenticación real y permisos por rol.
- Backend para los reportes.
- Widgets (xtool solo admite un target).
- Sincronización con servidores o iCloud.

## 6. Criterios de aceptación

1. La app abre en **Explorar** con el mapa, la barra de búsqueda y el selector
   de piso.
2. Buscar «laboratorio» muestra resultados; tocar uno traza la ruta y abre la
   tarjeta con distancia y minutos.
3. El selector de piso filtra los resultados y marca los edificios
   correspondientes.
4. «Iniciar navegación» muestra los pasos y permite avanzar hasta «¡Llegaste!».
5. El bookmark guarda el lugar y aparece en **Guardados**; «Cómo llegar» vuelve
   a Explorar con la ruta.
6. **Reportar** envía un reporte simulado y muestra el banner de éxito.
7. El icono de perfil abre **Administrar**; el FAB crea un lugar y el cambio se
   refleja al instante en el mapa y en la búsqueda.
8. Tocar un lugar en Administrar abre el formulario precargado; al guardar se
   actualiza sin duplicarse.
9. Mantener presionado un lugar abre el menú contextual (Editar / Eliminar);
   «Eliminar» muestra la confirmación nativa; al confirmar, el lugar desaparece
   y se muestra el banner de éxito.
10. Cancelar en la confirmación no borra nada.
11. La app se mantiene usable con la lista vacía.
