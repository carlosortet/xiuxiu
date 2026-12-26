# Pruebas del núcleo de Xiuxiu

Todas las pruebas usan datos **sintéticos**: contornos de labios generados por programa, sin cámara. Pasan por el mismo `Matcher` que usa la app. Compilado con Swift 6.4 y el SDK de Apple, ejecutado en el simulador iOS 27.2 a través de ios.doors.

## 1. Prueba básica (`XiuxiuTests.swift`, 25/12/2026)

| Prueba | Resultado |
|---|---|
| 4 frases, nuevas repeticiones | 12/12 correctas |
| Boca quieta | ignorada |
| Frase desconocida | rechazada |
| Tiempo por reconocimiento (12 muestras, compilación optimizada) | ~5 ms |

## 2. Las 100 frases catalanas (`CatalanTests.swift`, 26/12/2026)

**Cómo funciona**
- Cada frase de [`data/frases-ca.txt`](../../data/frases-ca.txt) se convierte en una secuencia de visemas (`data/scripts/visemes.py`) y luego en contornos de labios.
- 3 muestras de entrenamiento y 2 de prueba por frase (200 pruebas), más 20 frases distractoras que no están en el catálogo.
- Cada muestra varía la amplitud, la anchura y el ritmo, y en algunos niveles se pierden visemas al azar.
- Las semillas son fijas, así que el resultado se puede repetir.

| Variación del hablante | Acierto (1ª opción) | Acierto (entre 3 opciones) |
|---|---|---|
| Consistente (±8 % de amplitud, ±10 % de ritmo) | 196/200 (98 %) | 200/200 |
| Realista (±18 %, ±25 %, 10 % de visemas perdidos) | 153/200 (77 %) | 171/200 (86 %) |
| Dura (±30 %, ±35 %, 20 % de visemas perdidos) | 94/200 (47 %) | 128/200 (64 %) |

**Rechazo.** El umbral es la mediana de la distancia entre tus propias repeticiones × m.

Primera cifra de cada celda: aciertos que se aceptan. Segunda: distractores que se rechazan.

| m | Consistente | Realista | Dura |
|---|---|---|---|
| 1,0 | 145/196 · 20/20 | 113/153 · 17/20 | 83/94 · 8/20 |
| 1,2 | 173/196 · 20/20 | 133/153 · 11/20 | 92/94 · 2/20 |
| **1,5 (nuevo valor)** | 191/196 · 20/20 | 151/153 · 6/20 | 94/94 · 0/20 |
| 1,8 (valor anterior) | 196/196 · 19/20 | 153/153 · 0/20 | 94/94 · 0/20 |

**Qué aprendimos**
- Con el valor anterior (×1,8), las frases desconocidas casi nunca se rechazaban en cuanto la persona varía al articular. Lo bajamos a ×1,5. Hay que recalibrarlo con bocas reales.
- Las confusiones coinciden con el análisis de visemas: «On ets?» / «Ho tens?» / «Potser», «Bona nit» / «Molta sort» / «Bona tarda», «Ho sento molt» / «Molts petons».
- Tiempo: unos 114 ms por reconocimiento con 300 muestras guardadas.

**Límite.** El modelo de visemas y el generador son nuestros. Esto mide si el algoritmo separa 100 frases con variación controlada, **no** la precisión con caras, luz y Apple Vision reales.

## Qué se ha compilado

`Phrases.swift`, `Recommended.swift`, `LipTracker.swift`, `Session.swift` y las vistas SwiftUI compilan, y la pantalla «Les meves frases» se ve en catalán.

Las piezas exclusivas de macOS (`AppDelegate`, `HotKeys`, `TextInserter`, `OverlayPanel`) se sustituyen por stubs y **aún no se han compilado en un Mac**.
