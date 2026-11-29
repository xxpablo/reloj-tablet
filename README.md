# Reloj tablet

Reloj de escritorio siempre encendido para una tablet Android (Galaxy Tab S6 Lite) en Chrome.
Es una sola página, `index.html`, sin dependencias ni claves de API.

**Abrir:** https://xxpablo.github.io/reloj-tablet/

Funciona en cualquier navegador. Cada dispositivo guarda sus propios ajustes (ciudad, fondo, brillo y notas) en su navegador.
En Chrome para Android: menú ⋮ → **Agregar a la pantalla principal** para abrirlo como app, a pantalla completa.

## Qué muestra

- Hora, fecha y la semana actual. El botón **Ver mes** muestra el mes completo.
- Clima actual, pronóstico de las próximas 12 horas y de los próximos 5 días ([Open-Meteo](https://open-meteo.com)).
- Fondos a elegir: imagen satelital en vivo (GOES-19, NOAA), sonido del micrófono, temperatura exterior o ambiente con la cámara frontal.
- **Modo noche** de 22:00 a 07:00 (o con el botón de la luna): hora en rojo tenue, con su propio fondo (negro por defecto).
- Brillo en el borde derecho, notas con dictado por voz (`#notas`), vista solo fondo (`#fondo`) y acceso a Google Home.
- Pantalla siempre encendida y un leve desplazamiento cada minuto para no marcar la pantalla.

El micrófono y la cámara se analizan en el dispositivo: no se graba ni se envía nada.

## Publicar cambios

Cada `git push` a `main` actualiza GitHub Pages en uno o dos minutos.
Para recargar la pestaña abierta en la tablet y revisar errores (con la tablet conectada por ADB):

```powershell
adb forward tcp:9222 localabstract:chrome_devtools_remote
.\herramientas\cdp.ps1 -Match "*github.io/reloj-tablet*" -Reload -Wait 6 -Expr "document.title"
```

`herramientas/cdp.ps1` habla con Chrome de la tablet mediante el protocolo de DevTools: recarga la pestaña del reloj, muestra los errores de JavaScript y evalúa una expresión.
