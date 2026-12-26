# Xiuxiu 👄 · dictado silencioso para Mac

Articula una frase sin voz frente a la cámara y Xiuxiu la escribe donde tienes el cursor. En español, sin micrófono y sin conexión.

> **Estado: v0.1 experimental.** El núcleo (cámara, Vision, reconocimiento y vistas) compila y pasa pruebas sintéticas ([detalles](mac/Tests/README.md)); la app completa aún no se ha compilado en un Mac. Reconoce las **frases personales** que hayas grabado antes. Todavía no transcribe frases nuevas; eso llega en v0.2 (ver [PRD](PRD.md)).

## Descargar e instalar

Necesitas macOS 13 o posterior y las herramientas de Xcode (`xcode-select --install`). Abre Terminal y pega esto:

```bash
curl -L https://github.com/carlosortet/xiuxiu/archive/refs/heads/main.zip -o xiuxiu.zip \
  && unzip -q -o xiuxiu.zip && cd xiuxiu-main/mac && bash scripts/build-app.sh --install
```

Esto compila Xiuxiu en tu Mac, la copia en `/Applications` y la abre. Aparecerá 👄 en la barra de menús.

- Descarga directa del código: [xiuxiu-main.zip](https://github.com/carlosortet/xiuxiu/archive/refs/heads/main.zip)
- Permisos: **Cámara** (para ver tus labios) y **Accesibilidad** (para escribir en otras apps). Si recompilas, puede que tengas que volver a activar Accesibilidad.

## Cómo se usa

1. 👄 › **Mis frases…** Añade frases («Llego en diez minutos», «Te llamo luego»…), pulsa **Grabar**, articúlalas en silencio y pulsa **Parar**. Graba al menos 3 muestras de cada una.
2. En cualquier app, deja el cursor donde quieras escribir.
3. Pulsa **⌃⌥Espacio**, articula la frase y vuelve a pulsar **⌃⌥Espacio**.
4. Xiuxiu te enseña hasta 3 opciones. **⌃⌥Espacio** o **⌃⌥1** escriben la primera; **⌃⌥2/⌃⌥3**, las otras; **⌃⌥X** descarta.

Xiuxiu nunca pulsa Enviar, no escribe en contraseñas ni terminales y no sustituye texto seleccionado. Si cambias de ventana, no escribe y te ofrece copiar.

## Privacidad

El vídeo se analiza en memoria con Apple Vision y no se guarda. Solo se guardan los contornos de los labios de tus muestras, en `~/Library/Application Support/Xiuxiu/phrases.json`. La v0.1 no hace ninguna conexión de red.

## Contenido

| Ruta | Qué es |
|---|---|
| [PRD.md](PRD.md) | Requisitos de producto, competencia y hoja de ruta |
| [plan.md](plan.md) | Plan técnico y experimentos |
| [mac/](mac/) | App en Swift (Swift Package) |
| `mac/Sources/Xiuxiu/LipTracker.swift` | Cámara + Apple Vision → geometría de labios |
| `mac/Sources/Xiuxiu/Phrases.swift` | Frases, muestras y reconocimiento (DTW) |
| `mac/Sources/Xiuxiu/TextInserter.swift` | Escritura segura con Accesibilidad |
| `mac/Sources/Xiuxiu/Session.swift` | Ciclo leer → borrador → escribir |

## Proyectos relacionados

[farajgrow/lippy](https://github.com/farajgrow/lippy) es una app de Mac parecida, en inglés, basada en [Auto-AVSR](https://github.com/mpc001/auto_avsr) y Claude. Ver la comparación en el [PRD](PRD.md#3-lo-que-ya-existe-diciembre-de-2026).

Licencia: MIT.
