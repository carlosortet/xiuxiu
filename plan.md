# Xiuxiu · Dictado silencioso para Mac

**Primera meta** — Deja el cursor en Notas, activa Xiuxiu y articula «Llego en diez minutos» sin emitir sonido. Revisa la frase, confírmala y sigue escribiendo en el mismo sitio. La cámara se apaga al terminar y el micrófono permanece desactivado.

La primera decisión es comprobar si cuesta menos corregir lo que Xiuxiu entiende que escribir el mensaje entero. Para averiguarlo probaremos en paralelo la lectura de labios y la inserción de texto. Así podremos localizar el problema si una frase correcta acaba mal escrita o en otra ventana.

## 1. La experiencia que queremos

1. **Activar.** Xiuxiu vive en la barra de menús. Un atajo global configurable inicia una frase sin quitar el foco a la aplicación. La primera vez explica y solicita los permisos de cámara y Accesibilidad por separado.
2. **Hablar en silencio.** Un punto rojo señala que la cámara está activa. Una pequeña ventana flotante sin foco muestra «Acércate», «Más luz» o «Listo». Si hay dos caras o se pierde la boca, se detiene la lectura.
3. **Terminar.** Al repetir el atajo se apaga la cámara y aparece el borrador. Usar un final explícito permite hacer pausas dentro de una frase. Más adelante se probará el cierre automático por inactividad, con un límite de tiempo visible.
4. **Resolver dudas.** Si Xiuxiu duda entre «pala» y «bala», destaca la palabra y ofrece alternativas. Si falta información, pide repetir el fragmento. Los nombres, las cifras y las negaciones merecen una revisión especial. El usuario puede editar el borrador o descartarlo con Escape.
5. **Escribir.** Al confirmar, Xiuxiu comprueba que siguen activos la misma aplicación, ventana, campo y posición del cursor. Inserta el texto una sola vez. Si algo ha cambiado, conserva el borrador localmente hasta que el usuario elija el destino o lo descarte. Xiuxiu nunca pulsa Enviar.

La escritura automática por frases será opcional, solo en aplicaciones probadas y cuando haya suficiente evidencia de precisión. El texto provisional siempre se queda fuera del documento.

## 2. La incógnita que decide el proyecto

Los labios ofrecen pistas parciales. La posición de la lengua y la vibración de las cuerdas vocales pueden distinguir palabras que se ven prácticamente iguales. Un modelo de idioma ayuda a elegir entre posibilidades, pero también puede inventar una frase perfectamente natural.

Como referencia, [Ma y colaboradores](https://github.com/mpc001/Visual_Speech_Recognition_for_Multiple_Languages#model-zoo) publican un **44,5 % de tasa de error por palabra** en español con vídeo de CMU-MOSEAS. Esa cifra describe una prueba concreta. No predice el rendimiento de Xiuxiu con una cámara de portátil. Además, [Petridis y colaboradores](https://doi.org/10.1109/ICASSP.2018.8461596) observaron pérdidas de precisión al pasar del habla con voz a la articulación silenciosa.

**Decisión de partida.** Probar primero en español, con un usuario, un MacBook con Apple Silicon y frases cortas. Medir por separado el dictado libre y un repertorio de frases personales. Poder reconocer «Te llamo luego» entre veinte opciones sería útil, pero seguiría pendiente demostrar que podemos transcribir una frase nueva.

## 3. Primera semana de experimentos

### Días 1 y 2 · Dos pruebas independientes

- **Escritura.** Crear una utilidad nativa mínima en Swift. Desde el atajo, insertar una frase fija de prueba con tildes, ñ, signos y emoji. Probar Notas, TextEdit, Mail y un campo de Safari. Verificar cambios de ventana durante la espera, selección previa, permisos denegados y campos protegidos.
- **Vídeo.** Capturar con la cámara integrada, sin entrada de audio. Probar 720p a 30 imágenes por segundo si el equipo lo admite. Comprobar que la boca se mantiene centrada al inclinar la cabeza. Medir imágenes perdidas, retraso y tamaño útil del recorte.
- **Modelo.** Comprobar disponibilidad, licencia y ejecución local de un modelo visual en español. Reproducir su preparación de imagen y frecuencia de entrada antes de optimizar. Si no conseguimos pesos utilizables, registrar ese bloqueo y probar el repertorio personal con ejemplos consentidos.

### Días 3 a 5 · Medir antes de integrar

Realizar tres sesiones en días distintos. La cámara ve al usuario mientras este articula sin voz. Las frases de referencia se muestran en una pantalla de prueba y quedan fuera de la entrada del modelo. Intercalar palabras parecidas, nombres, importes, horas y negaciones. Variar la iluminación y la distancia.

| Sesión | Muestra propuesta | Para qué sirve |
|---|---|---|
| A · Preparación | 20 frases habituales, 3 repeticiones por frase | Preparar el repertorio personal y medir cuánto tarda la calibración |
| B · Ajuste | 20 repeticiones y 20 frases nuevas | Ajustar umbrales de duda y rechazo sin tocar la prueba final |
| C · Prueba reservada | 40 repeticiones, 60 frases inéditas y 20 gestos sin dictado | Medir frases conocidas, dictado libre y falsas activaciones por separado |

Entre los gestos de control incluir sonreír, bostezar, beber agua y permanecer inmóvil. En el modo de frases habituales, comprobar además que el sistema rechaza frases ajenas al repertorio. Una vez consultados los resultados de la sesión C, cualquier nuevo ajuste requiere otra prueba reservada.

**Entregable.** Una tabla con la frase esperada, el borrador literal, las alternativas, el tiempo hasta el borrador, las correcciones y el resultado final. Comparar el modelo visual solo, el mismo modelo con ayuda lingüística y el repertorio personal. Registrar si una corrección cambia el sentido. Usar frases ficticias y guardar solo datos de prueba autorizados.

## 4. Cómo construirlo en macOS

| Componente | Diseño propuesto |
|---|---|
| Aplicación | SwiftUI para ajustes y barra de menús. AppKit para una ventana flotante que no robe el foco. Atajo global registrable, sin monitorizar todo lo que escribe el usuario. |
| Cámara | AVFoundation con entrada de vídeo y un búfer circular en memoria. Procesar fuera del hilo de interfaz, descartar cuadros tardíos y apagar la cámara al cancelar, bloquear el Mac o perder el destino. |
| Boca | Vision localiza cara y labios. Usar ojos y nariz para estabilizar la cabeza, conservando el movimiento de la boca. Entregar la secuencia de píxeles normalizada al modelo temporal. |
| Reconocimiento | Prototipo local en PyTorch para comparar modelos y obtener varias hipótesis por frase. Para el repertorio, comparar secuencias con ejemplos personales y rechazar coincidencias débiles. |
| Texto | Un modelo de español reordena las hipótesis compatibles con el vídeo. Comparar con el resultado visual original. Permitir un diccionario personal voluntario. No leer el contenido de correos ni documentos para adivinar la frase. |
| Rendimiento | Evaluar Core ML después de medir la calidad. Comparar salida y latencia con el prototipo. Si el decodificador no se convierte, ejecutar el codificador en Core ML y mantener la decodificación local por separado. |

### Cómo escribir donde esté el cursor

- **Primera vía.** Con permiso de Accesibilidad, identificar el elemento enfocado y comprobar que admite escritura sobre el texto seleccionado. Insertar en el punto de edición. Si hay una selección, pedir permiso antes de sustituirla. Evitar reescribir todo el campo, lo que podría dañar formato o texto ajeno.
- **Si el editor no lo admite.** Ofrecer «Copiar» para que el usuario pegue manualmente. El portapapeles solo se modifica por petición expresa. Evaluar InputMethodKit como método de entrada instalable si varios editores importantes fallan.
- **Límites.** Bloquear la inserción en contraseñas, campos protegidos, terminales y destinos que no se puedan identificar con seguridad. Ante un fallo de confirmación, evitar reintentos que puedan duplicar el texto. Mantener una lista de compatibilidad por versión de macOS y aplicación.
- **Segunda ronda.** Probar Chrome, Google Docs, Word, Slack y WhatsApp. En cada uno verificar escritura en medio de un párrafo, sustitución autorizada, acentos, deshacer, cambios de foco y ausencia de envíos accidentales.

## 5. Qué resultados justifican avanzar

Son objetivos iniciales para decidir el siguiente paso. No son resultados medidos ni garantías comerciales.

| Prueba | Criterio propuesto |
|---|---|
| Integración | Al menos 99 inserciones correctas de 100 intentos válidos por aplicación compatible. Cero escrituras en destinos incorrectos, bloqueados o cancelados. Cualquier fallo de este tipo bloquea la automatización. |
| Dictado libre asistido | Tasa de error por palabra de hasta el 20 % en frases inéditas antes de correcciones. Contar una frase rechazada como palabras omitidas y comunicar aparte la tasa de rechazo. |
| Frases personales | Al menos 38 de 40 frases conocidas exactas. Rechazar al menos el 95 % de frases ajenas al repertorio. Cero textos ante los 20 gestos de control. |
| Rapidez | En el 95 % de las frases de hasta 5 segundos, presentar el borrador en 1,5 segundos o menos tras detener la captura. Medir también memoria, consumo y calentamiento durante 15 minutos. |
| Utilidad | Comparar 20 mensajes equivalentes por método, alternando el orden. Incluir activación, revisión y correcciones. Buscar un tiempo mediano al menos un 20 % menor que con el teclado, con igual fidelidad final. |

La tasa de error por palabra se calcula sumando sustituciones, omisiones e inserciones y dividiendo por las palabras de referencia. Para puntuar, unificar mayúsculas y puntuación, conservar negaciones y evaluar aparte nombres, cantidades y horas. Revisar tanto «son las dos» frente a «son las doce» como «voy» frente a «no voy».

**Si funciona el dictado libre**, integrar el flujo con revisión y ampliar la prueba a otras personas y equipos. **Si solo funciona el repertorio**, ofrecer frases personales en un modo claramente diferenciado y seguir investigando el dictado libre con datos de articulación silenciosa. **Si ambos fallan**, analizar recorte, iluminación, confusiones y latencia antes de invertir en entrenamiento. Mantener el requisito de silencio en las tres rutas.

## 6. Privacidad, licencias y calendario

- Procesar en el Mac, sin micrófono ni subida de imágenes. Borrar los fotogramas al terminar o cancelar. Para personalizar, pedir consentimiento aparte, proteger los ejemplos o representaciones en el equipo y ofrecer su borrado. Validar el flujo sin conexión y revisar que los registros no incluyan vídeo ni dictados.
- El [repositorio multilingüe](https://github.com/mpc001/Visual_Speech_Recognition_for_Multiple_Languages/blob/master/LICENSE) restringe su uso. Considerarlo únicamente para evaluación permitida y separada del producto. Antes de distribuir, verificar por separado código, pesos, datos y modelo de idioma. [Auto-AVSR](https://github.com/mpc001/auto_avsr#license) ofrece código Apache 2.0 y advierte que los pesos pueden tener otras condiciones. Si hace falta entrenar un modelo con datos autorizados, presupuestarlo como fase independiente.
- **Semana 1** — Informe de viabilidad en el Mac objetivo y decisión sobre el modo que merece continuar.
- **Semanas 2 y 3** — Si existe un modelo utilizable, integrar cámara, borrador, corrección, cancelación e inserción. Probar diariamente con mensajes reales no sensibles.
- **Semanas 4 a 6** — Optimizar, ampliar la matriz de aplicaciones y probar con 5 a 10 personas que den su consentimiento. Medir por usuario y separar usuarios nuevos de calibrados. Preparar una beta firmada y notarizada solo si se resuelven licencias, privacidad y compatibilidad.

Estimación para un prototipo con experiencia en macOS y aprendizaje automático y acceso al equipo de prueba. Entrenar desde cero o resolver licencias puede ampliar el plazo. La escritura automática queda para una evaluación posterior con una muestra mayor y umbrales de confianza calibrados.

## Referencias de implementación

[Permiso de cámara](https://developer.apple.com/documentation/avfoundation/requesting-authorization-to-capture-and-save-media) · [Cuadros de vídeo](https://developer.apple.com/documentation/avfoundation/avcapturevideodataoutput) · [Rasgos faciales](https://developer.apple.com/documentation/vision/vndetectfacelandmarksrequest) · [Texto seleccionado](https://developer.apple.com/documentation/applicationservices/kaxselectedtextattribute) · [Campos seguros](https://developer.apple.com/documentation/applicationservices/kaxsecuretextfieldsubrole) · [InputMethodKit](https://developer.apple.com/documentation/inputmethodkit) · [Core ML](https://developer.apple.com/documentation/coreml)
