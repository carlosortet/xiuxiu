# Xiuxiu · Documento de requisitos de producto (PRD)

**Versión 0.2 · 26 de diciembre de 2026 · Responsable: Carlos**
Plan técnico relacionado: [plan.md](plan.md) · Código: [mac/](mac/)

## 1. Resumen

Xiuxiu es una aplicación para Mac que convierte el movimiento silencioso de tus labios en texto, justo donde tienes el cursor. Activas un atajo, articulas la frase sin voz frente a la cámara del MacBook y el texto aparece en Mail, Notas, WhatsApp o cualquier campo compatible.

**Promesa:** dictar en una biblioteca, en una reunión o con un bebé dormido al lado, en español, sin micrófono y sin que el vídeo salga del Mac.

## 2. El problema

- El dictado por voz no sirve en silencio ni en espacios compartidos, y a muchas personas les da reparo hablar al ordenador.
- Teclear es lento para frases repetidas y no siempre es posible (movilidad reducida, manos ocupadas).
- Hay personas que no pueden emitir voz (laringectomía, afonía, ciertas enfermedades neuromusculares) y sí pueden articular.

## 3. Lo que ya existe (diciembre de 2026)

| Producto | Qué hace | Base técnica | Límites para nosotros |
|---|---|---|---|
| [Lippy de farajgrow](https://github.com/farajgrow/lippy) ([lippy.dev](https://lippy.dev/)) | App de Mac, código abierto (Apache-2.0), dicta en silencio donde está el cursor | Modelo [Auto-AVSR](https://github.com/mpc001/auto_avsr) entrenado con LRS2/LRS3/VoxCeleb2/AVSpeech + Claude para corregir | Solo inglés. Necesita clave de API de Anthropic (1–2 céntimos por dictado). Pesos del modelo **no comerciales**. Su propio informe: el modelo solo falla ~48 % de palabras; con Claude acierta ~2 de cada 3 frases. Pega usando el portapapeles. **Usa el mismo nombre.** |
| Lipflow ([noticia](https://alphasignal.ai/news/lipflow-lets-mac-users-silently-mouth-words-into-any-app)) | App de Mac de código abierto, dictado silencioso con calibración de unos 8 minutos | Auto-AVSR + MediaPipe + MLX, corrección opcional con Claude | Inglés. Igual restricción de licencia del modelo. |
| MAMO de Symphonic Labs ([cobertura](https://www.newsweek.com/symphonic-labs-lip-reading-software-tested-1952606)) | Órdenes silenciosas en el ordenador; también la web readtheirlips.com | Modelo propio | Sin noticias recientes; la web figura como no disponible. Ahora se centra en dispositivos para defensa. |

**Investigación en la que se basan:** LipNet (Assael et al., 2016), *Lip Reading Sentences in the Wild* (Chung et al., 2017), AV-HuBERT (Shi et al., Meta, 2022), *Visual Speech Recognition for Multiple Languages* (Ma et al., 2022: 44,5 % de error por palabra en español) y Auto-AVSR (Ma et al., ICASSP 2023).

**Conclusión:** la idea ya está demostrada en inglés. El hueco libre es el **español**, sin conexión, sin clave de API, con privacidad total y con una vía comercial limpia.

## 4. Posicionamiento

1. **Español primero.** Frases, nombres y números en español desde el primer día.
2. **Funciona sin conexión.** Ni vídeo ni texto salen del Mac. Sin cuentas ni claves.
3. **Aprende tu boca.** La calibración personal es el centro del producto.
4. **Nunca se equivoca de destino.** Comprueba la app y el campo antes de escribir, no usa el portapapeles por su cuenta y nunca pulsa Enviar.
5. **Licencia comercial limpia.** Modelos propios o con licencia compatible (pendiente, ver §10).

> **Nombre.** *Xiuxiu* viene del catalán *xiuxiuejar*, «susurrar». Es corto, suena a lo que hace y no choca con otras apps de lectura labial. Se descartaron *Lippy* (ya existe una app idéntica en lippy.dev) y *LipReader* (genérico y saturado).

## 5. Usuarios

| Perfil | Situación | Lo que necesita |
|---|---|---|
| Profesional en espacio compartido | Oficina abierta, biblioteca, tren | Respuestas cortas rápidas sin hablar |
| Persona sin voz | Laringectomía, afonía, ELA en fases iniciales | Comunicar frases habituales con fiabilidad |
| Persona con movilidad reducida en las manos | Teclear cansa o duele | Menos pulsaciones para frases frecuentes |

## 6. Alcance por versiones

### v0.1 · Frases personales (este repositorio)
Reconoce frases que el usuario ha grabado antes y las escribe en el campo activo.

- App en la barra de menús (👄), sin icono en el Dock.
- Pantalla «Mis frases»: añadir frases, grabar al menos 3 muestras por frase, borrar.
- `⌃⌥Espacio` empieza a leer; otra pulsación termina. Límite visible de 8 s.
- Seguimiento de labios con Apple Vision; comparación de secuencias (DTW) con tus muestras.
- Rechaza lo que no se parece a ninguna frase (umbral calculado con tus repeticiones).
- Borrador con hasta 3 alternativas: `⌃⌥1/2/3` o clic.
- Escritura mediante Accesibilidad, solo si siguen activos la misma app y el mismo campo. Bloquea contraseñas, terminales y texto seleccionado. Si no puede, ofrece un botón «Copiar».
- Solo guarda la geometría de los labios en `~/Library/Application Support/Xiuxiu/`. Nunca guarda vídeo.

### v0.2 · Dictado libre en español (experimental)
- Modelo visual de habla en español ejecutado en local (Core ML/MLX) que propone varias hipótesis.
- Modelo de lenguaje local en español para elegir la hipótesis más plausible, sin inventar contenido.
- Ajuste personal (como «Tune Lippy») con frases grabadas por el usuario.

### v1.0 · Producto
- Instalador firmado y notarizado (.dmg) con actualizaciones automáticas.
- Lista de compatibilidad por app. Método de entrada (InputMethodKit) para editores que no aceptan Accesibilidad.
- Modo manos libres con gesto de confirmación (asentir o negar con la cabeza).

### Fuera de alcance
Leer los labios de otras personas, grabar vídeo, iPhone/Windows (de momento), enviar mensajes automáticamente.

## 7. Requisitos funcionales

| ID | Requisito | Versión |
|---|---|---|
| F1 | Atajo global configurable que no capture el resto del teclado | 0.1 (fijo), 1.0 (configurable) |
| F2 | Indicador visible siempre que la cámara está encendida | 0.1 |
| F3 | Avisos «No veo tu boca», «Hay más de una cara» | 0.1 |
| F4 | Grabar, revisar y borrar muestras por frase | 0.1 |
| F5 | Rechazar frases desconocidas y gestos (sonreír, bostezar, beber) | 0.1 |
| F6 | Hasta 3 alternativas antes de escribir | 0.1 |
| F7 | Comprobar app y campo antes de insertar; insertar una sola vez | 0.1 |
| F8 | Bloquear contraseñas, terminales y sustitución de texto seleccionado | 0.1 |
| F9 | Dictado libre de frases nuevas en español | 0.2 |
| F10 | Diccionario personal (nombres, marcas) | 0.2 |
| F11 | Instalador firmado y actualizaciones | 1.0 |

## 8. Requisitos no funcionales

- **Privacidad:** cero tráfico de red en v0.1. Sin micrófono. Sin vídeo en disco.
- **Rendimiento:** borrador en ≤ 1,5 s tras terminar en el 95 % de las frases de hasta 5 s. CPU media < 30 % mientras lee en un M1.
- **Compatibilidad:** macOS 13+, Apple Silicon recomendado; cámara integrada o externa.
- **Accesibilidad:** todo se puede hacer con teclado; textos con buen contraste y VoiceOver.

## 9. Métricas de éxito

| Métrica | v0.1 | v0.2 |
|---|---|---|
| Frases personales exactas (20 frases, 3 muestras) | ≥ 38 de 40 | — |
| Frases ajenas rechazadas | ≥ 95 % | — |
| Escrituras en destino equivocado | 0 | 0 |
| Error por palabra en frases nuevas (español) | — | ≤ 20 % tras ajuste personal |
| Tiempo frente a teclear (20 mensajes) | −20 % en frases habituales | −20 % |

## 10. Riesgos

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Labios ambiguos («pala/bala», «dos/doce») | Alto | Alternativas visibles, revisión de cifras y negaciones, ajuste personal |
| Articular en silencio cambia el movimiento | Alto | Entrenar con muestras silenciosas del propio usuario |
| Licencias de modelos y datos (LRS3, etc. son no comerciales) | Alto para vender | Dataset propio en español con consentimiento o licencia comercial |
| Pronunciación de «Xiuxiu» fuera de Cataluña | Bajo | Explicar el origen en la web; posible lema «escribe en un susurro» |
| Apps que no aceptan escritura por Accesibilidad | Medio | Botón «Copiar» y método de entrada en v1.0 |
| Poca luz o cara de perfil | Medio | Avisos en vivo y recorte estable de la boca |

## 11. Distribución

- **Ahora (v0.1):** código en GitHub. Se compila en el propio Mac con un solo comando (necesita las herramientas de línea de comandos de Xcode). La app sale con firma ad hoc, así que Gatekeeper no la bloquea al compilarla uno mismo.
- **v1.0:** cuenta Apple Developer (99 USD al año), firma Developer ID, notarización y descarga .dmg desde las *Releases* de GitHub.

## 12. Preguntas abiertas

1. ¿Dominio? (xiuxiu.app y xiuxiu.dev no tenían web el 26/12/2026, falta confirmar si están registrados; .com, .ai y .cat están ocupados)
2. ¿Producto gratuito y abierto, o de pago con modelo propio?
3. ¿Primer público: profesionales o personas sin voz? Cambia la prioridad entre dictado libre y frases fiables.
4. ¿Colaborar con el proyecto de farajgrow (aportar español) en lugar de competir?
