# Reloj tablet

Reloj de escritorio siempre encendido para una tablet Android (Galaxy Tab S6 Lite) en Chrome.
Es un único archivo, `reloj.html`, sin dependencias ni claves de API.

## Qué muestra

- Hora, fecha y la semana actual. El botón **Ver mes** muestra el mes completo.
- Clima actual, pronóstico de las próximas 12 horas y de los próximos 5 días ([Open-Meteo](https://open-meteo.com)).
- Fondos a elegir: imagen satelital en vivo (GOES-19, NOAA), sonido del micrófono, temperatura exterior o ambiente con la cámara frontal.
- Brillo en el borde derecho, notas con dictado por voz (`#notas`), vista solo fondo (`#fondo`) y acceso a Google Home.
- Pantalla completa al tocar, pantalla siempre encendida y un leve desplazamiento cada minuto para no marcar la pantalla.

## En la tablet

El archivo vive en:

```
/sdcard/Android/data/com.android.chrome/files/reloj.html
```

y se abre en Chrome como `file:///sdcard/Android/data/com.android.chrome/files/reloj.html`.

## Actualizar desde el PC

Con la tablet conectada por ADB (depuración USB o inalámbrica):

```powershell
# subir la versión nueva (antes conviene respaldar la anterior en la tablet)
adb shell cp /sdcard/Android/data/com.android.chrome/files/reloj.html /sdcard/Android/data/com.android.chrome/files/reloj.respaldo.html
adb push reloj.html /sdcard/Android/data/com.android.chrome/files/reloj.html

# recargar la pestaña abierta y revisar errores
adb forward tcp:9222 localabstract:chrome_devtools_remote
.\herramientas\cdp.ps1 -Reload -Wait 6 -Expr "document.title"
```

`herramientas/cdp.ps1` habla con Chrome de la tablet mediante el protocolo de DevTools: recarga la pestaña del reloj, muestra los errores de JavaScript y evalúa una expresión.
