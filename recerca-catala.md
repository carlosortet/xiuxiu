# Xiuxiu y el catalán: lo que dice la investigación

26 de diciembre de 2026 · documento de trabajo

## Conclusión corta

1. **No existe ningún lector de labios en catalán que funcione solo con vídeo.** El único sistema publicado (BSC/UPC, 2026) usa vídeo *sintético* y solo funciona combinado con el audio. Con el vídeo solo falla del todo: 105 % de error de palabra.
2. **Faltan datos de bocas reales hablando en catalán.** El conjunto abierto más grande que hemos encontrado tiene 62 muestras catalanas, casi todas de una sola persona.
3. **Esto encaja con lo que hace Xiuxiu.** No transcribe catalán libre. Reconoce frases que cada persona ha grabado con su propia boca (Apple Vision + DTW), así que no depende de ningún modelo del idioma y funciona en catalán desde el primer día.
4. **Lo que de verdad podemos aportar** es el corpus que falta: vídeo de labios en silencio, en catalán, grabado con consentimiento, de muchas personas y frases. Es justo lo que los trabajos de BSC/UPC dicen no tener.

## 1. Estado del arte en catalán

### Buitrago, Gàlvez, Pareras, Hernando (BSC/UPC), marzo de 2026

*Bootstrapping Audio-Visual Speech Recognition in Zero-AV-Resource Scenarios with Synthetic Visual Data*. arXiv:2603.08249, licencia CC BY 4.0.

**Método**
- Toman audio catalán real: TV3Parla (291 h) y ParlamentParla (432 h).
- Generan caras que lo «pronuncian» con Wav2Lip+GAN sobre retratos de FFHQ.
- Resultado: 723 h de vídeo sintético.
- Entrenan AV-HuBERT Large (325 M de parámetros).

**Resultados (WER = error de palabra) en 51 min de emisión real**

| Sistema | WER catalán |
|---|---|
| Audio + vídeo (su modelo) | **19,6 %** |
| Solo audio (mismo modelo) | 23,1 % |
| Whisper large | 31,4 % |
| Whisper large-v3 | 18,3 % |
| **Solo vídeo** | **105 %** (inservible) |

- En castellano, añadir vídeo sintético mejora sistemas con datos reales: LIP-RTVE pasa de 9,3 a 8,1 y CMU-MOSEAS de 15,4 a 12,9.
- Código: <https://github.com/Pol-Buitrago/SynthAVSR>. No consta que se hayan publicado los datos ni los pesos.

**Lectura para Xiuxiu**
- El vídeo sintético enseña al modelo a *apoyarse* en los labios cuando hay ruido, pero no le enseña a *leerlos*.
- Wav2Lip genera bocas plausibles, no articulación precisa. Nuestro caso es el contrario: no hay audio, solo labios.

### Seguimiento, septiembre de 2026

Buitrago, Gàlvez, Hernando, arXiv:2609.31961. El aumento con datos sintéticos baja el error hasta un 16,2 % relativo. La conclusión es la misma: sirve como complemento del audio, no como sustituto.

### Oxford MultiVSR (Prajwal, Hegde, Zisserman, ICASSP 2025)

- Unas 12.000 h de YouTube en 13 idiomas. Los pesos se publicaron en junio de 2025 en <https://github.com/Sindhu-Hegde/multivsr>; no hemos encontrado la licencia.
- La tabla de resultados solo cubre 9 idiomas. **No hemos podido confirmar que el catalán esté incluido**: el PDF no se pudo leer en esta máquina y el README no lo nombra.
- Es lo más cercano a un modelo multilingüe de lectura de labios. Si incluyera catalán, sería la base natural para un modo «dictado libre» futuro.

### Mozilla Data Collective: dataset multilingüe de lectura de labios (mayo de 2026)

- Licencia CC BY-SA 4.0.
- Solo **62 muestras en catalán**, casi todas de una persona. Útil para hacer pruebas, insuficiente para entrenar.

### Referencia de otros idiomas

- Ma et al. (VSR multilingüe): 44,5 % de WER en castellano solo con vídeo, con cientos de horas reales.
- Lippy (farajgrow, inglés, Auto-AVSR + Claude) declara alrededor del 48 % de error con el modelo de labios solo.

Leer labios en frases libres sigue siendo difícil incluso en inglés.

## 2. Por qué el enfoque de Xiuxiu evita el problema

| | Transcripción libre (Lippy, BSC, MultiVSR) | Xiuxiu v0.1 |
|---|---|---|
| Necesita miles de horas en el idioma | Sí | No |
| Funciona en catalán hoy | No (solo vídeo) | Sí, con frases grabadas por la persona |
| Vocabulario | Abierto | Cerrado: tus frases (10–100) |
| Se adapta a tu boca | No | Es lo único que usa |
| Sin conexión | Depende | Siempre |
| Licencia de pesos | Normalmente no comercial | No hay pesos de terceros |

El límite es honesto: Xiuxiu no puede escribir algo que no hayas grabado antes. Por eso importa elegir bien las frases (sección 3).

## 3. Las 100 frases y la prueba sintética

No existe una lista oficial de «las 100 frases más frecuentes del catalán». Los corpus de frecuencia (CUCWeb, Corpus Textual Informatitzat, subtítulos) cuentan palabras, no frases de mensajería.

Hemos seleccionado 100 frases cortas del uso diario en chats, correo y reuniones, repartidas en ocho categorías: salutacions, cortesia, respostes, temps i llocs, preguntes, feina, família i casa, estat d'ànim. Están en [`data/frases-ca.txt`](data/frases-ca.txt), con 20 frases *distractoras* que no están en el catálogo para medir el rechazo.

### Visemas

Los labios no distinguen /p/ de /b/ ni de /m/, ni /t/ de /d/, /n/, /l/ o /s/. Agrupamos los sonidos catalanes en 10 visemas (`P F T K X A E I O U`) con una conversión aproximada de grafía a visema (`data/scripts/visemes.py`).

Lo que sale al analizar el catálogo:

- **Homofemas visuales.** «On ets?» y «Ho tens?» se ven idénticas (`OTET`). Una persona tampoco las distinguiría sin contexto.
- **Pares muy próximos** (distancia de edición normalizada ≤ 0,2):
  - «Què en penses?» / «Queda pendent»
  - «Bona nit» / «Molta sort»
  - «Com estàs?» / «Com ha anat?»
  - «Molt bé» / «Tot bé?»
  - «Què fas?» / «Què vols?»
- **Frases de una sílaba** («Sí», «No», «Val», «Fet») dan muy poca señal.

### Prueba sintética con el reconocedor real

[`mac/Tests/CatalanTests.swift`](mac/Tests/CatalanTests.swift) convierte cada frase en contornos de labios y pasa por el mismo `Matcher` que usa la app:

- 3 muestras de entrenamiento y 2 de prueba por frase.
- 20 distractores.
- Tres niveles de variación (amplitud, anchura, ritmo y visemas «comidos»).

Resultados en [`mac/Tests/README.md`](mac/Tests/README.md).

**Límite importante.** Son datos sintéticos generados con nuestro propio modelo de visemas. Miden si el algoritmo separa 100 frases y dónde se confunde. **No** miden la precisión con caras reales, luz real ni Apple Vision real. Esa cifra solo la dará una prueba con personas.

## 4. Qué haremos con esto

1. **Catálogo recomendado en la app.** El botón «Afegeix les frases recomanades» carga las 100 frases. Cada persona graba las que usa (mínimo 3 veces).
2. **Avisos de confusión.** Al añadir una frase visualmente casi igual a otra («On ets?» / «Ho tens?»), la app lo avisa y sugiere otra forma de decirla («On estàs?»).
3. **Prueba piloto real.** 10–20 personas catalanohablantes, las 100 frases, 3 + 2 repeticiones. Mediremos top-1, top-3 y el rechazo de frases desconocidas.
4. **Corpus abierto y voluntario: «Xiuxiu Corpus».** Con opción explícita de participar y licencia CC BY-SA, solo los puntos de los labios (no la cara ni el vídeo), lo que reduce mucho el riesgo de privacidad. Sería el primer corpus catalán de lectura de labios en silencio.
5. **Colaboraciones posibles.**
   - BSC / Projecte Aina (Generalitat): tienen modelos de lengua y voz en catalán, y les faltan datos visuales reales.
   - Grupo VEU de la UPC: autores de los trabajos citados.
6. **v1.0, dictado libre.** Solo si aparecen pesos multilingües con licencia usable que incluyan catalán (MultiVSR u otro), o cuando el corpus propio sea suficiente. Un modelo de lengua catalán (p. ej. de Projecte Aina) podría reordenar las hipótesis.

## Fuentes

- arXiv:2603.08249 — <https://arxiv.org/abs/2603.08249>
- arXiv:2609.31961 — <https://arxiv.org/abs/2609.31961>
- SynthAVSR — <https://github.com/Pol-Buitrago/SynthAVSR>
- MultiVSR — <https://github.com/Sindhu-Hegde/multivsr>
- Lippy — <https://github.com/farajgrow/lippy>
