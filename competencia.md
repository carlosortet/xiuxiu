# Xiuxiu frente a la competencia

26 de diciembre de 2026. Fuentes: READMEs y código de cada proyecto, fichas de las tiendas, artículos citados al final.

## ¿Alguna app lee labios en catalán? No.

| Producto | Idiomas | Cómo lo hemos comprobado |
|---|---|---|
| **Lippy** (farajgrow, Mac) | Solo inglés | Usa el modelo Auto-AVSR, entrenado con vídeos en inglés (LRS2, LRS3, VoxCeleb2, AVSpeech), y un tokenizador de 5.000 trozos de palabras inglesas (`unigram5000`). El modelo no puede *producir* texto en catalán. La interfaz también es solo en inglés (`lang="en"`). |
| **Lipflow** (amywork777, Mac) | Inglés; un fork añade ruso | Misma base que Lippy (LRS3). El fork de SergeiNikolenko añade ruso con AV-HuBERT y MuAViC-ru, con licencia no comercial. No hemos encontrado otros idiomas. |
| **SRAVI** (Liopa, iOS/Android, hospitales) | Solo inglés | La ficha de App Store solo lista inglés. El soporte multilingüe se anunció en 2021 y no ha llegado a salir. |
| **Read Their Lips / MAMO** (Symphonic Labs) | Sin lista publicada | La web está «temporalmente no disponible» en 2026. |
| **LipTyp** (TFG, FIB-UPC) | Sin confirmar | Estudio de viabilidad. Su propio resumen dice que el reconocimiento visual disponible no basta para que sea funcional. No es un producto. |
| **SynthAVSR** (BSC/UPC, investigación) | Catalán y castellano | Necesita el audio. Con el vídeo solo falla en el 105 % de las palabras. No es una app. |

Una búsqueda en catalán («aplicació lectura de llavis català») no encuentra ninguna app.

No podemos demostrar que no exista ninguna, pero no hay nada publicado ni en tiendas.

## Funcionalidades una a una

✅ lo tiene · ❌ no lo tiene · 🟡 parcial

| Funcionalidad | Lippy | Lipflow | SRAVI | **Xiuxiu hoy** | ¿Podemos tenerlo o superarlo? |
|---|---|---|---|---|---|
| Dictar frases nuevas (vocabulario abierto) | ✅ inglés | ✅ inglés | ❌ | ❌ | Difícil. No hay modelo catalán que funcione solo con vídeo. Es la v0.2, con corpus propio. |
| **Funciona en catalán** | ❌ | ❌ | ❌ | ✅ | **Ya es nuestra ventaja** |
| Lista de frases propias | 🟡 snippets (disparador en inglés) | ❌ | ✅ unas 40 de hospital | ✅ las que quieras, en cualquier idioma | ✅ |
| Catálogo de frases listo | ❌ | ❌ | ✅ hospital, inglés | ✅ 100 frases catalanas | Añadir paquete «hospital» en catalán |
| Funciona con cualquier acento o variante (central, valenciano, balear, alguerés) | ❌ | ❌ | ❌ | ✅ aprende tu boca | ✅ además, paquetes por variante |
| Calibración personal | ✅ beta | ✅ 8 min | ❌ | ✅ es el núcleo | ✅ |
| Aprende mientras lo usas | ✅ | ✅ | ❌ | ❌ | **Fácil:** guardar como muestra cada frase aceptada |
| Varias alternativas | 2 | 🟡 | 3 | 3 | ✅ |
| Aviso de frases que se ven iguales | ❌ | ❌ | ❌ | ✅ | ✅ exclusivo |
| Confirmar o descartar con la cabeza (asentir o negar) | ✅ | ❌ | ❌ | ❌ | **Posible:** Vision da la inclinación de la cara |
| Atajo configurable, mantener o alternar | ✅ | 🟡 | — | ❌ fijo, alternar | Fácil |
| Activar diciendo una frase en silencio | ✅ «Hey Lippy» beta | ❌ | — | ❌ | Posible: «Xiuxiu, escriu» |
| Editar el texto antes de escribirlo | ✅ | 🟡 | ❌ | ❌ | Fácil |
| Frase corta que escribe un texto largo (snippets) | ✅ | ❌ | ❌ | 🟡 la frase es el texto | **Fácil:** campo «text que s'escriu» por frase |
| **Hablar en voz alta por ti** (personas sin voz) | ❌ | ❌ | ✅ inglés | ❌ | **Fácil y muy valioso:** voces catalanas del sistema (p. ej. Montse) |
| Corrección con IA y estilo por app | ✅ Claude, de pago | ✅ Claude o modelo local | ❌ | ❌ | Innecesario con frases fijas. En v0.2, modelo catalán local |
| Diccionario y correcciones aprendidas | ✅ | ✅ | ❌ | ❌ | v0.2 |
| Historial | ✅ | ❌ | 🟡 | ❌ | Fácil |
| **Sin conexión** | ❌ envía texto a Claude | ✅ si se usa el modelo local | ❌ servidor | ✅ siempre | ✅ |
| Coste por uso | 1–2 céntimos | 0 o API | Gratis | 0 | ✅ |
| Uso comercial permitido | ❌ pesos no comerciales | ❌ | Propietario | ✅ MIT, sin pesos de terceros | ✅ |
| Requisitos | M1+, macOS 14.6, 3 GB | M1+, 1,2 GB | Móvil | macOS 13, también Intel, pocos MB | ✅ |
| Escribir en la app activa | ⌘V y restaura el portapapeles | ⌘V | Pantalla y voz | Accesibilidad con comprobación de destino; si no puede, botón «Copia» | 🟡 Ellos llegan a más apps. Añadir pegado como alternativa, con confirmación |
| No escribe en contraseñas | ✅ | ? | — | ✅ además terminales y texto seleccionado | ✅ |
| Firmada, notarizada, se actualiza sola | ✅ | ❌ | ✅ | ❌ se compila a mano | Cuenta de desarrollador (99 USD al año) |
| Probada con personas | 🟡 un hablante | 🟡 20 frases | ✅ estudio clínico: 16 pacientes, 43 % a la primera, 67 % entre 3 | ❌ solo datos sintéticos | **Prioridad:** piloto en catalán |
| Plataformas | Mac | Mac (forks en Win/Linux) | iOS, Android | Mac | iPhone/iPad en v1.0 (el núcleo ya compila en iOS) |

## Resumen

- **Ya somos mejores** en catalán (los únicos), en funcionar sin conexión, en coste, en licencia, en requisitos, en seguridad al escribir y en avisar de frases que se ven iguales.
- **Nos faltan** el dictado libre (que nadie tiene en catalán), aprender mientras lo usas, gestos de cabeza, frases que escriben textos largos, voz en alto, editar antes de escribir, historial, un atajo configurable y una instalación firmada.
- Todo eso, salvo el dictado libre y la firma, se puede hacer con lo que ya tenemos (Vision, AVFoundation, AppKit) y sin modelos nuevos.

## Cómo hacer valer el catalán

1. **«Parla per mi»:** la frase reconocida se dice en voz alta con una voz catalana del Mac (o del iPhone).
   - Hace lo mismo que SRAVI, pero en catalán, sin servidor y gratis.
   - Público claro: personas laringectomizadas o intubadas en hospitales catalanes (Vall d'Hebron, Bellvitge, Sant Pau, Hospital Clínic).
2. **Paquetes de frases:**
   - «Hospital» («Tinc set», «Em fa mal aquí», «Crida la infermera», «Vull veure la meva família»…).
   - «Feina», «Família».
   - Variantes valenciana («Arribe en deu minuts») y balear.
3. **Aprende de tu boca y de tu variante:** cada frase aceptada se guarda como muestra nueva.
4. **Avisos de frases parecidas en catalán**, con una alternativa sugerida.
5. **Corpus obert de llavis en català:** voluntario, solo puntos de los labios.
   - Es lo que les falta al BSC/UPC y a Projecte Aina.
   - Abre la puerta a colaboración y financiación pública (política lingüística, Aina, salud).
6. **Dictado libre en catalán (v0.2):** solo cuando haya datos reales. Ahí seríamos los primeros del mundo.

## Fuentes

- Lippy: <https://github.com/farajgrow/lippy>, <https://lippy.dev/> (MODEL_LICENSE.md, README, código)
- Lipflow: <https://github.com/amywork777/lipflow>, fork en ruso: <https://github.com/SergeiNikolenko/lipflow>
- SRAVI: <https://www.odycy.com/en-gb/health-apps/support-apps/communication-tools/sravi>, <https://www.biometricupdate.com/202106/loose-lips-indeed-ai-system-hears-when-people-only-mouth-words>
- Estudio clínico de SRAVI: Fassler et al., *Otolaryngol Head Neck Surg* 2026, <https://pubmed.ncbi.nlm.nih.gov/41485241/>
- Read Their Lips: <https://www.uselumen.ai/tool/read-their-lips/>
- LipTyp (FIB-UPC): <https://upcommons.upc.edu/handle/2117/395964>
- SynthAVSR (BSC/UPC): <https://arxiv.org/abs/2603.08249>
