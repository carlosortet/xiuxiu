# Xiuxiu · Documento de requisitos de producto (PRD)

**Versión 0.3 · 26 de diciembre de 2026 · Responsable: Carlos**
Plan técnico relacionado: [plan.md](plan.md) · Investigación en catalán: [recerca-catala.md](recerca-catala.md) · Competencia: [competencia.md](competencia.md) · Frases: [data/](data/) · Código: [mac/](mac/)

## 1. Resumen

Xiuxiu es una aplicación para Mac que convierte el movimiento silencioso de tus labios en texto, justo donde tienes el cursor. Activas un atajo, articulas la frase sin voz frente a la cámara del MacBook y el texto aparece en Mail, Notas, WhatsApp o cualquier campo compatible.

**Promesa:** dictar en una biblioteca, en una reunión o con un bebé dormido al lado, **en catalán**, sin micrófono y sin que el vídeo salga del Mac.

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

**En catalán:** el único sistema publicado es el de BSC/UPC (Buitrago et al., arXiv:2603.08249, 2026). Entrena con 723 h de vídeo **sintético** (Wav2Lip sobre audio de TV3 y el Parlament). Combinado con el audio logra un 19,6 % de WER; **con el vídeo solo, un 105 %: no lee labios**. Tampoco hay datos reales abiertos: el dataset de Mozilla Data Collective tiene 62 muestras catalanas. Detalles en [recerca-catala.md](recerca-catala.md).

**Conclusión:** la idea ya está demostrada en inglés. Nadie la ofrece en **catalán**, y el enfoque de Xiuxiu (frases personales, sin modelo del idioma) funciona en catalán desde el primer día. El hueco es: catalán, sin conexión, sin clave de API, con privacidad total y con una vía comercial limpia.

## 4. Posicionamiento

1. **Especializada en catalán.** Interfaz en catalán, 100 frases recomendadas del día a día ([data/frases-ca.txt](data/frases-ca.txt)) y avisos de frases que en los labios se ven iguales («On ets?» / «Ho tens?»). El castellano y otros idiomas funcionan igual con frases propias.
6. **El corpus que falta.** Con consentimiento explícito, Xiuxiu puede crear el primer corpus abierto de lectura de labios en silencio en catalán (solo puntos de los labios, nunca vídeo). Es lo que les falta a los grupos de investigación catalanes.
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
| Catalanohablante | Los dictados por voz y los lectores de labios existentes funcionan peor o nada en catalán | Una herramienta pensada para su lengua |

## 6. Alcance por versiones

### v0.1 · Frases personales (este repositorio)
Reconoce frases que el usuario ha grabado antes y las escribe en el campo activo.

- App en la barra de menús (👄), sin icono en el Dock.
- Interfaz en catalán. Pantalla «Les meves frases»: añadir frases, cargar las 100 recomendadas, grabar al menos 3 muestras por frase, borrar. Aviso si una frase nueva se ve igual que otra ya guardada.
- `⌃⌥Espacio` empieza a leer; otra pulsación termina. Límite visible de 8 s.
- Seguimiento de labios con Apple Vision; comparación de secuencias (DTW) con tus muestras.
- Rechaza lo que no se parece a ninguna frase (umbral calculado con tus repeticiones).
- Borrador con hasta 3 alternativas: `⌃⌥1/2/3` o clic.
- Escritura mediante Accesibilidad, solo si siguen activos la misma app y el mismo campo. Bloquea contraseñas, terminales y texto seleccionado. Si no puede, ofrece un botón «Copiar».
- Solo guarda la geometría de los labios en `~/Library/Application Support/Xiuxiu/`. Nunca guarda vídeo.

### v0.2 · Corpus catalán y dictado libre (experimental)
- Programa piloto con 10–20 catalanohablantes y las 100 frases. Corpus voluntario y abierto de geometría de labios.
- Modelo visual de habla ejecutado en local (Core ML/MLX), solo si hay pesos con licencia usable que incluyan catalán (p. ej. MultiVSR) o se entrena con el corpus propio.
- Modelo de lengua catalán local (p. ej. de Projecte Aina) para elegir la hipótesis más plausible, sin inventar contenido.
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
| F9 | Dictado libre de frases nuevas en catalán | 0.2 |
| F12 | Catálogo de 100 frases catalanas y aviso de frases visualmente iguales | 0.1 |
| F13 | Donación voluntaria de muestras al corpus abierto | 0.2 |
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
| 100 frases catalanas: acierto entre las 3 opciones (piloto real) | ≥ 85 % | ≥ 90 % |
| Frases ajenas rechazadas | ≥ 95 % | — |
| Escrituras en destino equivocado | 0 | 0 |
| Error por palabra en frases nuevas (catalán) | — | ≤ 30 % tras ajuste personal |
| Tiempo frente a teclear (20 mensajes) | −20 % en frases habituales | −20 % |

## 10. Riesgos

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Labios ambiguos («On ets?» / «Ho tens?», «Bona nit» / «Molta sort») | Alto | Alternativas visibles, aviso al añadir frases parecidas, ajuste personal |
| Rechazo débil de frases desconocidas cuando la persona articula de forma variable (prueba sintética: 6 de 20) | Alto | Calibrar el umbral con bocas reales; pedir más muestras; confirmación siempre visible |
| Articular en silencio cambia el movimiento | Alto | Entrenar con muestras silenciosas del propio usuario |
| Licencias de modelos y datos (LRS3, etc. son no comerciales) | Alto para vender | Corpus propio en catalán con consentimiento |
| Mercado catalán pequeño | Medio | El motor no depende del idioma; el catalán es la especialización y la puerta a financiación pública (Projecte Aina, política lingüística) |
| Apps que no aceptan escritura por Accesibilidad | Medio | Botón «Copiar» y método de entrada en v1.0 |
| Poca luz o cara de perfil | Medio | Avisos en vivo y recorte estable de la boca |

## 11. Distribución

- **Ahora (v0.1):** código en GitHub. Se compila en el propio Mac con un solo comando (necesita las herramientas de línea de comandos de Xcode). La app sale con firma ad hoc, así que Gatekeeper no la bloquea al compilarla uno mismo.
- **v1.0:** cuenta Apple Developer (99 USD al año), firma Developer ID, notarización y descarga .dmg desde las *Releases* de GitHub.

## 12. Preguntas abiertas

1. ¿Dominio? (xiuxiu.app y xiuxiu.dev no tenían web el 26/12/2026, falta confirmar si están registrados; .com, .ai y .cat están ocupados)
2. ¿Producto gratuito y abierto, o de pago con modelo propio?
3. ¿Primer público: profesionales o personas sin voz? Cambia la prioridad entre dictado libre y frases fiables.
4. ¿Proponer colaboración a BSC / UPC (grupo VEU, autores de SynthAVSR) y a Projecte Aina para el corpus?
5. ¿Mantener el castellano como segundo idioma de la interfaz?
