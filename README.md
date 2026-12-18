# 🎮 Nexus

**Juega, valora, comparte.** Biblioteca digital de videojuegos construida como práctica de maquetación con **Bootstrap 5** y personalización mediante **Sass**.

[![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)](https://developer.mozilla.org/es/docs/Web/HTML)
[![Bootstrap](https://img.shields.io/badge/Bootstrap-5.3-7952B3?logo=bootstrap&logoColor=white)](https://getbootstrap.com/)
[![Sass](https://img.shields.io/badge/Sass-1.107-CF649A?logo=sass&logoColor=white)](https://sass-lang.com/)
[![JavaScript](https://img.shields.io/badge/JavaScript-Vanilla-F7DF1E?logo=javascript&logoColor=black)](https://developer.mozilla.org/es/docs/Web/JavaScript)
[![Node.js](https://img.shields.io/badge/Node.js-18%2B-339933?logo=node.js&logoColor=white)](https://nodejs.org/)

> Proyecto académico de desarrollo web · Sin frameworks de JavaScript, sin backend.

---

## ✨ Características

- **Cinco páginas navegables**: inicio, biblioteca, descubrir, perfil y acceso.
- **Imágenes responsivas**: `<picture>` con `srcset` en WebP y fallback JPG/PNG.
- **Multimedia**: tráiler en `<video>` (WebM + MP4) y música en `<audio>` (OGG + MP3), ambos con `controls`.
- **Tema claro/oscuro** con persistencia en `localStorage` y detección de `prefers-color-scheme`.
- **Búsqueda en vivo** de juegos por título, manipulando el DOM sin frameworks.
- **Grid responsive** de tarjetas con portadas en formato 3:4.
- **Sass modular** organizado en parciales, mixins y variables de marca.
- **Accesibilidad**: enlace «saltar al contenido», `aria-*`, foco visible, `prefers-reduced-motion` y textos alternativos.
- **Enlaces relativos** para navegar también abriendo los archivos con `file://`.

## 📄 Páginas

| Página | Contenido |
| --- | --- |
| [`src/html/index.html`](./src/html/index.html) | Portada con hero, tráiler y juegos destacados. |
| [`src/html/biblioteca.html`](./src/html/biblioteca.html) | Colección personal con buscador. |
| [`src/html/descubrir.html`](./src/html/descubrir.html) | Recomendaciones con buscador. |
| [`src/html/perfil.html`](./src/html/perfil.html) | Perfil de usuario y estadísticas. |
| [`src/html/login.html`](./src/html/login.html) | Acceso/registro y reproductor de audio. |

## 🛠️ Tecnologías

| Herramienta | Uso |
| --- | --- |
| HTML5 | Estructura semántica, `<picture>`, `<video>` y `<audio>`. |
| Bootstrap 5.3 | Grid, componentes y utilidades. |
| Sass (Dart Sass) | Variables, mixins y parciales compilados a CSS. |
| JavaScript | Tema, búsqueda y validación de formularios. |
| FFmpeg | Generación de assets WebP/JPG y OGG/MP3. |
| Google Fonts | Tipografías *Roboto* y *Titillium Web*. |

## 🚀 Puesta en marcha

### Requisitos

- [Node.js](https://nodejs.org/) 18 o superior
- npm

### Instalación

```bash
git clone https://github.com/Zereth013/proyecto-disenio.git
cd proyecto-disenio
npm install
```

### Compilación de estilos

```bash
npm run sass:build
```

El CSS generado se guarda en `src/css/miestilo.css`. Para compilar automáticamente mientras editas:

```bash
npm run sass
```

Abre `src/html/index.html` en el navegador. Los enlaces son relativos, así que funciona con `file://`, aunque se recomienda un servidor local o una extensión como **Live Server**.

### Scripts de mantenimiento

| Script | Descripción |
| --- | --- |
| `npm run sass` | Compila Sass en modo *watch*. |
| `npm run sass:build` | Compila Sass una vez. |
| `powershell -File _scripts/verificar-html.ps1` | Comprueba rutas, atributos, fallbacks y reproductores. |
| `powershell -File _scripts/completar-media.ps1` | Regenera los JPG y el OGG a partir de los recursos originales (requiere FFmpeg). |

## 📁 Estructura del proyecto

```text
proyecto-disenio/
├── src/
│   ├── html/                 # Páginas del sitio
│   ├── css/
│   │   └── miestilo.css      # CSS compilado (no editar a mano)
│   ├── js/
│   │   └── main.js           # Tema, búsqueda y formularios
│   ├── scss/
│   │   ├── miestilo.scss     # Punto de entrada
│   │   ├── _variables.scss
│   │   ├── _mixins.scss
│   │   ├── _layout.scss
│   │   ├── _cards.scss
│   │   ├── _botones.scss
│   │   ├── _theme.scss
│   │   ├── _auth.scss
│   │   └── _media.scss
│   ├── media/                # Assets optimizados y usados por la web
│   │   ├── images/           # WebP + JPG/PNG
│   │   ├── audio/            # OGG + MP3
│   │   └── videos/           # WebM + MP4
│   └── media-bruto/          # Recursos originales sin optimizar
├── docs/
│   └── informe-testing.md    # Pruebas multi-dispositivo y multi-navegador
├── _scripts/                 # Verificación y generación de assets
├── package.json
└── package-lock.json
```

## 🎨 Personalización

La paleta y las variables de Bootstrap se definen en `src/scss/_variables.scss`:

```scss
$primary:   #7B2CBF;
$secondary: #5A189A;
$dark:      #3C096C;
$body-bg:   #10002B;
$card-bg:   #240046;
```

Después de modificarlas, vuelve a compilar con `npm run sass:build`. Los ajustes de cada tema viven en `src/scss/_theme.scss`.

## ✅ Verificación

Consulta [`docs/informe-testing.md`](./docs/informe-testing.md) para las capturas en escritorio y móvil y las evidencias de carga de audio/vídeo en Chromium y Firefox.

## 📝 Créditos

Proyecto académico de práctica. Las portadas y nombres de los videojuegos pertenecen a sus respectivos estudios y distribuidoras; se utilizan únicamente con fines educativos. Tipografías servidas por [Google Fonts](https://fonts.google.com/).
