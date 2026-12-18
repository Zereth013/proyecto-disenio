# Informe de testing multi-dispositivo y multi-navegador

**Proyecto:** Nexus · **Fecha:** 18/12/2026 · **Alcance:** páginas `index.html` y `login.html`, imágenes responsivas y reproductores multimedia.

## Entorno

| Navegador | Motor | Versión | Perfiles probados |
| --- | --- | --- | --- |
| Chromium (Chrome for Testing) | Blink | 161.0.8219.4 | Escritorio 1440 × 900 y móvil 390 × 844 |
| Mozilla Firefox | Gecko | 162.0.1 | Escritorio 1440 × 900 y móvil 390 × 844 |

Las pruebas se automatizaron con Playwright sirviendo `src/` por HTTP local, para reproducir el comportamiento real de `srcset`, `<source>` y `preload="metadata"`. Se ejecuta con:

```bash
npm run test:media
```

## Resultados

| Comprobación | Chromium | Firefox |
| --- | --- | --- |
| Carga de `index.html` sin errores de consola ni respuestas 4xx/5xx | ✅ | ✅ |
| Imágenes: 0 rotas en ambos perfiles | ✅ | ✅ |
| Selección de WebP en portadas y capturas | ✅ | ✅ |
| Fallback JPG/PNG disponible | ✅ | ✅ |
| `<video controls>` carga `trailer.webm` con MP4 como respaldo | ✅ `readyState 4`, sin errores | ✅ `readyState 4`, sin errores |
| `<audio controls>` carga `login.ogg` con MP3 como respaldo | ✅ `readyState 4`, sin errores | ✅ `readyState 4`, sin errores |
| Sin desbordamiento horizontal en móvil | ✅ | ✅ |
| Reproductores integrados, sin romper la maquetación | ✅ | ✅ |

## Evidencias (escritorio, 1440 × 900)

### Chromium — Inicio con vídeo

![Chromium escritorio - inicio](./capturas/chromium-desktop-index.png)

### Chromium — Acceso con audio

![Chromium escritorio - acceso](./capturas/chromium-desktop-login.png)

### Firefox — Inicio con vídeo

![Firefox escritorio - inicio](./capturas/firefox-desktop-index.png)

### Firefox — Acceso con audio

![Firefox escritorio - acceso](./capturas/firefox-desktop-login.png)

## Evidencias (móvil, 390 × 844)

### Chromium — Inicio

![Chromium móvil - inicio](./capturas/chromium-mobile-index.png)

### Firefox — Inicio

![Firefox móvil - inicio](./capturas/firefox-mobile-index.png)

## Detalle de multimedios

| Elemento | Formato preferido | Respaldo | Resultado |
| --- | --- | --- | --- |
| Tráiler (`index.html`) | `trailer.webm` (`video/webm`) | `trailer.mp4` (`video/mp4`) | `currentSrc` = `trailer.webm`, controles activos, `readyState 4`, sin eventos `error`. |
| Música (`login.html`) | `login.ogg` (`audio/ogg`) | `login.mp3` (`audio/mpeg`) | `currentSrc` = `login.ogg`, controles activos, `readyState 4`, sin eventos `error`. |

## Conclusión

La web carga correctamente en dos navegadores y dos tamaños de pantalla. Las imágenes usan WebP con fallback y los reproductores conservan sus controles y su integración visual sin provocar desbordamientos ni errores de carga.
