# EPNnav

Aplicación iOS de navegación indoor para el campus de la Escuela Politécnica
Nacional (EPN). Proyecto del Taller 05 de Aplicaciones Móviles.

## Qué incluye

- Mapa esquemático del campus con búsqueda y selector de piso.
- Ruta hacia el lugar seleccionado, con distancia y tiempo estimado.
- Navegación paso a paso hasta el destino.
- Lista de lugares guardados y formulario de reportes.
- CRUD administrativo de lugares (crear, leer, actualizar y eliminar), con
  confirmación y aviso de éxito.

## Stack

- SwiftUI + `@Observable` (MVVM).
- `xtool` para compilar desde Linux/WSL y firmar con una Apple ID gratuita.
- Store en memoria (`EPNNavStore`); sin SwiftData por limitaciones del entorno.
- Mapa prototipo dibujado con `Canvas` y coordenadas normalizadas (sin GPS).

## Compilar

Desde WSL:

```bash
cd ~/ios/EPNnav
. "$HOME/.local/share/swiftly/env.sh"
export PATH="$HOME/.local/bin:$PATH"
xtool dev build
```

Para instalar en un iPhone conectado, `xtool dev run` con el relay configurado.
El procedimiento completo está en
[DOCUMENTACION-TALLER05.md](DOCUMENTACION-TALLER05.md), sección 7.

## Documentación

- [SPEC.md](SPEC.md) — alcance y requisitos.
- [DECISIONES.md](DECISIONES.md) — decisiones técnicas y sus motivos.
- [DOCUMENTACION-TALLER05.md](DOCUMENTACION-TALLER05.md) — informe, guion del
  video y explicación del árbol nativo.

## Estado

Prototipo académico. La ruta y las distancias son de ejemplo; el mapa se puede
sustituir por MapKit cuando existan coordenadas reales del campus.
