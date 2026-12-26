# Pruebas del núcleo de Xiuxiu

`XiuxiuTests.swift` genera secuencias sintéticas de labios (4 frases, 3 muestras cada una, con ritmo y ruido distintos) y comprueba el reconocedor (`Matcher`) sin cámara.

Resultado del 25/12/2026, compilado con Swift 6.4 y el SDK de Apple (simulador iOS 27.2):

| Prueba | Resultado |
|---|---|
| Frases conocidas, nuevas repeticiones | 12/12 correctas |
| Boca quieta | ignorada |
| Frase desconocida | rechazada (distancia 0,198 frente a un umbral de 0,056) |
| Tiempo por reconocimiento (12 muestras, build de depuración en simulador) | ~460 ms |

`Phrases.swift`, `LipTracker.swift`, `Session.swift` y las vistas SwiftUI compilan sin errores. Las piezas exclusivas de macOS (`AppDelegate`, `HotKeys`, `TextInserter`, `OverlayPanel`) se sustituyeron por stubs en esa prueba y **aún no se han compilado en un Mac**.

Son datos sintéticos: no miden la precisión con labios reales.
