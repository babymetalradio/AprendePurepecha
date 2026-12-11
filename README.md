# Aprende Purépecha

App para aprender purépecha (lengua de Michoacán): vocabulario por temas con
audio de pronunciación. Hecha en **Flutter**, el APK se arma con GitHub Actions.

> **Versión Flutter** (desde diciembre de 2026). La versión anterior estaba
> hecha en Godot 4.x y mostraba pantalla negra en el Galaxy A54 de Manuel
> (incluso con el renderizador Compatibility); la rama
> [`godot`](https://github.com/babymetalradio/AprendePurepecha/tree/godot)
> conserva ese código. También se intentó una versión nativa en Kotlin, que
> no se pudo completar en este entorno. Esta versión en Flutter usa su propio
> motor de dibujo y no depende del renderizador del teléfono.

> El contenido (palabras, audios, imágenes) viene de la app
> "Vamos a aprender Purépecha" v1.0 (Manuvo / Laboratorio de Ciudadanía
> Digital, 2016). Es material de terceros y se usa **solo para el aprendizaje
> personal de Manuel, no para publicar ni redistribuir**.

## Cómo funciona el contenido

La app **no** lleva el contenido dentro del APK. Al abrirla por primera vez
descarga el paquete de contenido, lo extrae al directorio de documentos de la
app y ahí queda guardado; las siguientes veces ya no descarga nada. Sin
internet muestra un mensaje y un botón de reintentar.

URL de descarga del paquete (GitHub Release v1.0):

```
https://github.com/babymetalradio/AprendePurepecha/releases/download/v1.0/contenido.zip
```

## El paquete `contenido.zip` (14.23 MB)

```
contenido.zip
├── contenido.json            # índice: lecciones, palabras, rutas de audio/imagen
├── audio/
│   ├── p2/p2_sound_*.mp3
│   ├── p5/p5_audio_*.mp3  +  p6_audio_posesivo_*.mp3
│   ├── p8/p8_audio_*.mp3
│   ├── p10/1.mp3 ... 10.mp3
│   ├── p11/11.mp3 ... 100.mp3, 200.mp3, 300.mp3, 400.mp3
│   ├── p13/p13_audio_*.mp3
│   ├── p14/p14_audio_*.mp3
│   ├── p16/p16_audio_*.mp3
│   ├── p18/p18_audio_*.mp3
│   ├── p19/p19_audio_*.mp3
│   ├── p21/p21_audio_*.mp3
│   ├── p22/p22_audio_*.mp3
│   ├── p24/p24_audio_*.mp3
│   ├── p26/p26_audio_*.mp3
│   └── p27/p27_audio_*.mp3
└── imagenes/
    ├── p2/content_p2_img_*.png
    ├── p4/content_img_p4_*.png
    ├── p8/content_p8_img_*.png
    ├── p10/content_p10_img_*.png
    ├── p13/content_img_p13_*.png
    ├── p14/content_img_p13_*.png
    ├── p16/content_p16_img_*.png
    ├── p18/ ... (vacío: cuerpo no tiene imágenes por palabra)
    ├── p21/content_p21_img_*.png
    ├── p22/content_p22_img_*.png
    ├── p24/content_p24_img_*.png
    ├── p26/content_p26_img_*.png
    ├── p27/content_p27_img_*.png
    └── generales/content_img_p5_p7_img_*.png   # familia
```

- 369 entradas en el ZIP: 1 JSON + 239 MP3 + 129 imágenes.
- Imágenes: se usa la variante `_on` (la ilustración a color) y se reducen a
  máximo 800 px de ancho (solo 4 necesitaron reducción; el resto ya era menor).
- El ZIP se generó con `tools/fusionar_contenido.py` (código Godot, en la
  rama `godot`); el material intermedio queda en `contenido-src/`
  (contenido.json + audio/ + imagenes/ + MERGE_LOG.md, solo local).

## Formato de `contenido.json`

```json
{
  "app": "Aprende Purépecha",
  "version": "1.0.0",
  "fuente": "Contenido de 'Vamos a aprender Purépecha' v1.0 (Manuvo / Laboratorio de Ciudadanía Digital). Solo para aprendizaje personal, no publicar.",
  "lecciones": [
    {
      "id": 1,
      "nombre": "Saludar",
      "intros": [
        {"purepecha": "¿Nách'i wantap'erasini?", "espanol": "¿Cómo nos presentamos?"}
      ],
      "palabras": [
        {
          "purepecha": "Tsípku",
          "espanol": "Mañana",
          "audio": "audio/p4/...mp3",
          "imagen": "imagenes/p4/content_img_p4_1.png"
        }
      ]
    }
  ]
}
```

- `audio` e `imagen` son rutas relativas dentro del ZIP (o `null` si no hay).
- `intros` son las frases de encabezado del glosario original (1–2 por lección).

## Contenido incluido (v1.0)

| Lección | Palabras | Con audio | Con imagen |
|---|---:|---:|---:|
| 1 Saludar | 26 | 8 | 14 |
| 2 Familia | 30 | 14 | 8 |
| 3 Cocina | 21 | 18 | 18 |
| 4 Números | 104 | 103 | 10 |
| 5 Animales | 27 | 26 | 26 |
| 6 Comida | 22 | 19 | 19 |
| 7 Partes del cuerpo | 19 | 15 | 0 |
| 8 Vestimenta | 18 | 14 | 14 |
| 9 Fiesta | 9 | 6 | 6 |
| 10 Paisaje | 26 | 16 | 16 |
| **Total** | **302** | **240** | **132** |

Además: 17 frases de encabezado como intros de lección.

El español es el del glosario transcrito (manda sobre las glosas derivadas de
nombres de archivo): corrige los números grandes (200, 300, 400), "Carne",
"Rebozo", "Cerro, Campo", "Casa, Cabaña" y da traducción real a los posesivos
(Juchiiti = Mi, mío; Juchaari = Nuestro, nuestra; etc.).

## Huecos conocidos (no se inventó nada)

- **63 palabras sin audio**: los 6 saludos (solo existen como diálogos
  completos en p4, sin clip individual), las frases de presentación sueltas
  ("Ji", "ísí", los verbos "Arhikwani"...), las 6 frases de parentesco de p6
  y palabras sueltas del glosario sin clip propio.
- **170 palabras sin imagen**: sobre todo la lección 7 (Partes del cuerpo no
  tiene imágenes por palabra en el original, solo la figura del niño) y los
  números 11–103 (solo 1–10 tienen imagen).
- **137 MP3 del OBB no se usan**: música de fondo (11), títulos de lección,
  los 60 diálogos de saludos p4, los 8 audios de frases de parentesco p6 (no
  se pudo mapear con seguridad qué audio es cada frase), los audios de los
  personajes Sofía y Margarita (sin frase en el glosario), `true/false`,
  `uno.mp3`, `k.mp3` y los 2 marcados `(NO)`.
- **Mapeos por nombre/semántica, sin verificar el audio escuchándolo**: las 8
  frases "Yo me llamo..." se ligaron a los audios `p2_sound_*` por el nombre
  del personaje, y los 6 posesivos a `p6_audio_posesivo_*` por significado
  (mi/tu/de él/nuestro/de ustedes/de ellos). Si alguno suena distinto al
  texto, hay que corregirlo a mano.

## La app (Flutter)

- `lib/main.dart` — punto de entrada y tema (colores oscuros verdes).
- `lib/contenido.dart` — modelos (Lección, Palabra, Intro) y manejo del
  paquete: descarga del ZIP, extracción y lectura de audios/imágenes.
- `lib/pantallas.dart` — las 4 pantallas: descarga, inicio, lección y
  tarjeta de palabra.
- `android/` — scaffold Android estándar de Flutter, paquete
  `com.babymetalradio.aprendepurepecha`, vertical, versión 1.0.0.
- `.github/workflows/android-debug.yml` — GitHub Actions arma el APK debug en
  cada push a `main` (artefacto `AprendePurepecha-debug-apk`) y lo publica
  también en el release
  [`flutter-debug`](https://github.com/babymetalradio/AprendePurepecha/releases/tag/flutter-debug).

Pantallas: descarga del contenido (primer uso) → lista de 10 lecciones →
lista de palabras (con las intros de cada lección arriba) → tarjeta de palabra
(imagen si la tiene, palabra en purépecha, español y botón Escuchar).

## Compilar en local

```sh
flutter pub get
flutter analyze
flutter build apk --debug
```

## Notas

- El APK debug de cada build usa un certificado debug nuevo, así que **no se
  instala encima de la versión Godot**: hay que desinstalar la app vieja
  primero.
- El `gradle-wrapper.jar` no se guarda en el repo (es binario); el workflow
  lo regenera con `gradle wrapper` antes de compilar.
