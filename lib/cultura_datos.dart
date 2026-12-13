import 'package:flutter/material.dart'; // ignore: deprecated_member_use

/// Contenido de la sección Cultura: lecturas cortas en español
/// sobre historia y cultura purépecha, cada una con su quiz.
/// Va embebido en la app (no en el paquete descargable) para que
/// se pueda leer sin descargar nada más.
/// Fuentes: INAH, UNESCO, CONANP, Secretaría de Cultura, Gobierno
/// de Michoacán, UNAM y diccionarios especializados (consultadas
/// en diciembre de 2026).

/// Una pregunta del quiz de un tema de cultura.
class PreguntaCultura {
  final String pregunta;
  final List<String> opciones;

  /// Índice de la opción correcta en [opciones].
  final int correcta;

  const PreguntaCultura({
    required this.pregunta,
    required this.opciones,
    required this.correcta,
  });
}

/// Una frase clave en purépecha de un tema de cultura, con su
/// traducción. El audio va en el contenido descargable:
/// `audio/cultura/<clave>-<número>.mp3` (desde 1).
class FraseCultura {
  final String purepecha;
  final String espanol;

  const FraseCultura({required this.purepecha, required this.espanol});
}

/// Un tema de cultura: lectura, datos curiosos y quiz.
class TemaCultura {
  /// Clave estable para guardar el avance en progreso.json.
  final String clave;
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final List<String> parrafos;
  final List<String> datosCuriosos;
  final List<PreguntaCultura> preguntas;

  /// Frases clave en purépecha del tema.
  final List<FraseCultura> frases;

  /// Preguntas del quiz basadas en las frases en purépecha.
  final List<PreguntaCultura> preguntasPurepecha;

  const TemaCultura({
    required this.clave,
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.parrafos,
    required this.datosCuriosos,
    required this.preguntas,
    this.frases = const [],
    this.preguntasPurepecha = const [],
  });
}

/// Los temas de la sección, en orden.
const temasCultura = <TemaCultura>[
  TemaCultura(
    clave: 'imperio-purepecha',
    titulo: 'El imperio purépecha',
    subtitulo: 'El reino que los mexicas no pudieron conquistar',
    icono: Icons.castle_outlined,
    parrafos: [
      "Mucho de lo que sabemos sobre los orígenes purépechas viene de la tradición oral. Cada año, durante la fiesta llamada Equata Cónscuaro, el sacerdote mayor contaba durante horas la historia de sus antepasados. Hacia 1540, ese relato fue puesto por escrito en la Relación de Michoacán, atribuida al franciscano fray Jerónimo de Alcalá. Según esa tradición, Tariácuri fue el gobernante que comenzó a unir los pueblos de la ribera del lago de Pátzcuaro. Su capital estaba en Pátzcuaro y repartió el poder entre su hijo Hiquingaje, que quedó en Pátzcuaro, y sus sobrinos Hirepan y Tangáxoan, que gobernaron Ihuatzio y Tzintzuntzan, respectivamente. Con el tiempo, el poder se concentró en Tzintzuntzan, sobre todo durante el gobierno de Tzitzipandácuare, hacia mediados del siglo XV.",
      "Tzintzuntzan, cuyo nombre se interpreta como “lugar de colibríes”, llegó a ser la capital del señorío purépecha, también llamado tarasco en las fuentes coloniales. A la llegada de los españoles tenía unos 30,000 habitantes, según el INAH. Allí vivía el irecha o cazonci, el gobernante principal, y desde allí se tomaban las decisiones políticas, económicas y religiosas de un territorio que abarcaba gran parte del actual Michoacán y zonas de estados vecinos. Su monumento más conocido es la Gran Plataforma, una enorme terraza artificial de unos 450 metros de largo por más de 250 de ancho. Sobre ella se levantan cinco yácatas: basamentos que combinan una parte rectangular escalonada con otra semicircular. Encima de ellas estuvieron los templos.",
      "Los purépechas fueron contemporáneos y enemigos del imperio mexica. Los mexicas intentaron expandirse hacia el occidente, pero nunca lograron someterlos. Hacia 1476-1477, las fuerzas del tlatoani Axayácatl fueron derrotadas por los guerreros del gobernante Tzitzipandácuare en la frontera oriental de Michoacán. La organización militar purépecha, sus fortificaciones fronterizas y su dominio del cobre y de aleaciones como el bronce ayudaron a defender el reino. Los purépechas fueron de los principales pueblos mesoamericanos en trabajar los metales, con los que hacían herramientas, ornamentos y armas.",
      "Después de la caída de Tenochtitlan en 1521, las tropas de Cristóbal de Olid llegaron a Tzintzuntzan en 1522. No hubo una batalla comparable a la de Tenochtitlan: el último gobernante, Tangáxoan II, mantuvo al principio una relación de sometimiento y tributo con los españoles. Sin embargo, en 1530 Nuño de Guzmán lo hizo juzgar y ejecutar, y con ello terminó la independencia del señorío purépecha. Años después llegó Vasco de Quiroga, primer obispo de Michoacán. Trasladó la sede episcopal a Pátzcuaro y en 1540 fundó allí el Colegio de San Nicolás Obispo, una de las primeras instituciones educativas de América. En el colegio se enseñaba la lengua purépecha a quienes trabajarían en la evangelización, y a los indígenas se les enseñaban oficios, a leer y a escribir. Por su cercanía con la población, Quiroga es recordado como “Tata Vasco”, aunque su obra formó parte del proceso de colonización y cristianización.",
    ],
    datosCuriosos: [
      "La Gran Plataforma de Tzintzuntzan está integrada por varias toneladas de piedras que, según el INAH, fueron acarreadas a mano.",
      "La lengua purépecha no ha podido emparentarse con ninguna otra lengua mesoamericana conocida; su origen sigue siendo un misterio para los investigadores.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta:
            "Según la tradición recogida en la Relación de Michoacán, ¿quién comenzó a unir los pueblos del lago de Pátzcuaro?",
        opciones: [
          "Axayácatl",
          "Tariácuri",
          "Vasco de Quiroga",
          "Cristóbal de Olid",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Cuántas yácatas hay sobre la Gran Plataforma de Tzintzuntzan?",
        opciones: ["Tres", "Cuatro", "Cinco", "Siete"],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿Qué forma tienen las yácatas?",
        opciones: [
          "Solo circular",
          "Una parte rectangular escalonada unida a otra semicircular",
          "Forma de pirámide con cuatro lados iguales",
          "Forma de cono sin escalones",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: "¿Qué ocurrió hacia 1476-1477?",
        opciones: [
          "Los mexicas conquistaron Tzintzuntzan",
          "Los purépechas derrotaron a las fuerzas de Axayácatl",
          "Llegaron las tropas de Cristóbal de Olid",
          "Vasco de Quiroga fundó el Colegio de San Nicolás",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: "¿Qué fundó Vasco de Quiroga en Pátzcuaro en 1540?",
        opciones: [
          "La Gran Plataforma",
          "El Colegio de San Nicolás Obispo",
          "La ciudad de Tzintzuntzan",
          "El imperio mexica",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji japundani exesïnka', espanol: 'Yo veo el lago'),
      FraseCultura(purepecha: 'Tzintzuntzan k\'éri ireta', espanol: 'Tzintzuntzan es un pueblo grande'),
      FraseCultura(purepecha: 'Ji iretarhu xanharasïnka', espanol: 'Yo camino en el pueblo'),
      FraseCultura(purepecha: 'Jwáta k\'éri', espanol: 'El cerro es grande'),
      FraseCultura(purepecha: 'Jucha p\'urhépecha uantakua uandasïnkakxï', espanol: 'Nosotros hablamos purépecha'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji japundani exesïnka»?',
        opciones: ['Tzintzuntzan es un pueblo grande', 'Yo veo el lago', 'El cerro es grande', 'Yo camino en el pueblo'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «Nosotros hablamos purépecha» en purépecha?',
        opciones: ['Jwáta k\'éri', 'Ji iretarhu xanharasïnka', 'Jucha p\'urhépecha uantakua uandasïnkakxï', 'Tzintzuntzan k\'éri ireta'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «japunda» en purépecha?',
        opciones: ['cerro', 'pueblo', 'lago', 'noche'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'pasta-de-cana',
    titulo: 'La pasta de caña de maíz',
    subtitulo: 'Los Cristos que pesan como una pluma',
    icono: Icons.church_outlined,
    parrafos: [
      "Antes de la llegada de los españoles, los purépechas ya hacían imágenes de sus dioses con pasta de caña de maíz, también llamada “pasta de Michoacán”. Los cronistas coloniales contaban que se usaba por ser muy liviana: así las deidades podían llevarse con facilidad, incluso a la guerra. Casi ninguna de aquellas imágenes prehispánicas sobrevivió. Según el cronista fray Francisco Mariano de Torres, en 1525 muchas imágenes de caña fueron quemadas públicamente en Tzintzuntzan, mientras que las de piedra, oro y plata fueron arrojadas al lago de Pátzcuaro. Por eso, gran parte de lo que sabemos de la técnica viene de las esculturas cristianas hechas después y de los estudios de restauración.",
      "La pasta se preparaba con el corazón o médula de la caña de maíz, molido y mezclado con un engrudo natural llamado tatzingueni, obtenido de bulbos de orquídea. Primero se formaba un armazón ligero, por ejemplo con hojas secas de maíz amarradas, pequeños soportes de madera liviana como el colorín y, en partes finas como los dedos, hasta plumas de pavo. Sobre ese armazón se colocaban tela o papel amate y después se modelaba la pasta. Al secar, la superficie se cubría con una capa fina parecida al estuco, se pintaba y se pulía. El resultado era una escultura hueca, no un bloque macizo de madera o piedra.",
      "En el siglo XVI, esa técnica indígena se puso al servicio del cristianismo. Vasco de Quiroga impulsó la producción de imágenes en la región de Pátzcuaro, donde trabajaron imagineros reconocidos como Matías de la Cerda y su hijo Luis de la Cerda. Allí se elaboraron numerosos Cristos crucificados y otras imágenes, como la Virgen de la Salud de Pátzcuaro. Era una obra mestiza: el material y la técnica eran indígenas, mientras que la imagen representada, las proporciones y parte del acabado seguían modelos europeos. Las esculturas de caña llegaron a verse también en España, Filipinas y algunos países de Sudamérica, pero la producción michoacana es una de las mejor documentadas.",
      "¿Por qué pesan tan poco? Porque están huecas por dentro y están hechas con materiales vegetales secos y de poca densidad: médula de caña, hojas de maíz, papel amate y madera ligera. Una figura del tamaño de una persona podía pesar alrededor de seis o siete kilos. El Cristo de Churubusco, del siglo XVI y probablemente procedente de Michoacán, mide dos metros de altura y pesa solo siete kilos. El cronista fray Jerónimo de Mendieta escribió que estos crucifijos huecos, aun siendo de la corpulencia de un hombre muy grande, pesaban tan poco que podía llevarlos un niño. Esa ligereza los hacía ideales para procesiones, en especial las de Semana Santa, y explica por qué se les ha llamado “los dioses más ligeros del mundo”.",
    ],
    datosCuriosos: [
      "El Cristo de Churubusco mide dos metros y pesa siete kilos; en su interior los restauradores encontraron madera de colorín, papel amate, pasta de caña, goma de orquídea y fragmentos de documentos.",
      "El tatzingueni, el engrudo usado para unir la pasta, se extraía de una orquídea de la región del lago de Pátzcuaro.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta:
            "¿Para qué usaban los purépechas la pasta de caña antes de la Conquista?",
        opciones: [
          "Para construir yácatas",
          "Para hacer imágenes ligeras de sus dioses",
          "Para fabricar monedas de cobre",
          "Para escribir códices",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: "¿Qué es el tatzingueni?",
        opciones: [
          "Una piedra volcánica",
          "Un engrudo natural obtenido de bulbos de orquídea",
          "Una madera muy pesada",
          "Un pigmento azul",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: "¿Cómo se empezaba a formar una escultura de pasta de caña?",
        opciones: [
          "Tallando un bloque macizo de piedra",
          "Fundiendo cobre en un molde",
          "Con un armazón ligero de hojas de maíz, madera liviana y otros materiales",
          "Apilando ladrillos de barro",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿Por qué pesan tan poco estas esculturas?",
        opciones: [
          "Porque son huecas y están hechas con materiales vegetales ligeros",
          "Porque están rellenas de plumas de colibrí",
          "Porque el maíz flota en el aire",
          "Porque son mucho más pequeñas que una persona",
        ],
        correcta: 0,
      ),
      PreguntaCultura(
        pregunta: "¿Cuánto pesa el Cristo de Churubusco, que mide dos metros?",
        opciones: [
          "Setenta kilos",
          "Treinta y cinco kilos",
          "Siete kilos",
          "Cien kilos",
        ],
        correcta: 2,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji jak\'i jimpo úsïnka', espanol: 'Yo hago cosas con la mano'),
      FraseCultura(purepecha: 'Ima Tata Diosï úsïndi', espanol: 'Él hace una imagen religiosa'),
      FraseCultura(purepecha: 'Tsiri sesi', espanol: 'El maíz es bueno'),
      FraseCultura(purepecha: 'Ji ánchikuarhisïnka', espanol: 'Yo trabajo'),
      FraseCultura(purepecha: 'Tata Diosï sesi jásï', espanol: 'La imagen religiosa es bonita'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji jak\'i jimpo úsïnka»?',
        opciones: ['Él hace una imagen religiosa', 'Yo hago cosas con la mano', 'Yo trabajo', 'El maíz es bueno'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «La imagen religiosa es bonita» en purépecha?',
        opciones: ['Ji ánchikuarhisïnka', 'Tsiri sesi', 'Tata Diosï sesi jásï', 'Ima Tata Diosï úsïndi'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «tsiri» en purépecha?',
        opciones: ['fiesta', 'mano', 'maíz', 'lago'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'danza-de-los-viejitos',
    titulo: 'La Danza de los Viejitos',
    subtitulo: 'Los abuelos que zapatean como jóvenes en Jarácuaro',
    icono: Icons.music_note_outlined,
    parrafos: [
      "Si ves a cuatro “viejitos” encorvados, apoyados en su bastón, que de pronto se enderezan y zapatean con una energía que no parece de su edad, estás viendo la Danza de los Viejitos, una de las danzas más conocidas de Michoacán y de México. Su casa es Jarácuaro, un pueblo de la región del lago de Pátzcuaro, en el municipio de Erongarícuaro. Ahí la danza no es solo un espectáculo para visitantes: forma parte de las fiestas religiosas del pueblo, como la del santo patrono San Pedro, el 29 de junio, además de Navidad, Reyes y Corpus, según los registros del Centro de Información y Documentación Alberto Beltrán (CID) de la Secretaría de Cultura federal.",
      "¿De dónde viene? Aquí hay que ser cuidadosos. La tradición popular cuenta que antes de la llegada de los españoles ya existía una danza llamada T'arche Uarakua, que se ofrecía a Tata Jurhiata, el Dios Viejo o Dios Sol, para pedir buenas cosechas, y que solo podían bailarla los petámunis, los ancianos más sabios de la comunidad. Esa es la historia que más se repite en libros y revistas. Sin embargo, otros investigadores señalan que las fechas en que hoy se baila pertenecen al calendario católico, y por eso ubican su forma actual en la época colonial. Lo más honesto es decir que la danza que hoy conocemos es fruto de un encuentro: raíces purépechas muy antiguas mezcladas con música, instrumentos y fiestas traídas en tiempos coloniales.",
      "La misma tradición popular cuenta que, durante la Conquista, la danza fue prohibida y se siguió bailando en secreto, perdiendo poco a poco su sentido ritual y ganando un tono de burla: los viejitos encorvados, con sus achaques y caídas fingidas, se reían de los conquistadores ya envejecidos. Sea o no exacta esa parte del relato, el humor sí es el corazón de la danza actual. Los danzantes caminan doblados, tiemblan, se caen, se hacen los cansados… y de repente arrancan con zapateados rapidísimos, filas, círculos y vueltas tomados del bastón, como en el son de El Trenecito. La gracia está en el contraste: parecen frágiles, pero bailan con una fuerza tremenda.",
      "El traje ayuda mucho a contar esa historia. Llevan camisa y calzón blancos de manta, bordados en punto de cruz con motivos de animales, grecas y hasta el nombre del pueblo; encima, un jorongo o sarape de colores; un sombrero de palma con listones de colores colgando del ala; un paliacate rojo al cuello; y huaraches de suela gruesa —en muchas versiones, de madera— para que el zapateado suene fuerte, como un instrumento más. La pieza más famosa es la máscara: un rostro de anciano sonriente, de tono rosado, hecho de madera, pasta de caña o barro, con cabello blanco de ixtle. Y no puede faltar el bastón, en el que se apoyan para fingir cansancio… y para impulsarse en los pasos más vigorosos.",
      "La música la ponen conjuntos de cuerdas: violín, guitarra y vihuela, a veces con jarana o guitarrón, tocando sones y también pirekuas con letra en purépecha. En los registros de Jarácuaro de 1974, el grupo del maestro Gervasio López Isidro tenía cuatro danzantes y tres músicos, y su repertorio incluía sones como El Saludo, El Caballito, Flor de Lago, Olas del Lago y El Trenecito. Así, entre risas y zapateados, la danza sigue diciendo algo muy serio: que los viejos guardan la memoria del pueblo, y que esa memoria todavía sabe bailar.",
    ],
    datosCuriosos: [
      "En una entrevista grabada en 1974, el propio maestro Gervasio López explicó que los pasos y sones actuales de la danza de Jarácuaro eran suyos: los había hecho para los viejos de su pueblo, a quienes les gustaba la música y bailar. Es decir, una tradición “antigua” también se sigue creando.",
      "Según la tradición popular, en el origen bailaban cuatro danzantes: uno con máscara de joven, que representaba la estación que nacía, y los demás como las estaciones pasadas.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta:
            "¿De qué pueblo de la región del lago de Pátzcuaro es originaria la Danza de los Viejitos?",
        opciones: [
          "Tzintzuntzan",
          "Jarácuaro",
          "Janitzio",
          "Santa Fe de la Laguna",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "Según la tradición popular, ¿cómo se llamaba la danza antigua y a quién se ofrecía?",
        opciones: [
          "Animecha Kejtzitakua, a las ánimas",
          "Pirekua, a la Virgen de la Salud",
          "T'arche Uarakua, a Tata Jurhiata, el Dios Viejo o Dios Sol",
          "Uárukua, al dios del fuego",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿En qué consiste el humor de la danza?",
        opciones: [
          "En que los danzantes cantan coplas burlonas al público",
          "En que fingen ser ancianos frágiles y de pronto zapatean con mucha energía",
          "En que se disfrazan de animales del lago",
          "En que bailan sin música, solo con el bastón",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Para qué sirve la suela gruesa o de madera de los huaraches?",
        opciones: [
          "Para no resbalar en la orilla del lago",
          "Para proteger los pies del frío",
          "Para que el zapateado suene fuerte",
          "Para bailar sobre el agua",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta:
            "¿Qué instrumentos acompañan la danza en los registros de Jarácuaro?",
        opciones: [
          "Tambora y clarinete",
          "Violín, guitarra y vihuela",
          "Marimba y arpa",
          "Piano y trompeta",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji warhasïnka', espanol: 'Yo bailo'),
      FraseCultura(purepecha: 'Ima warhasïndi', espanol: 'Él baila'),
      FraseCultura(purepecha: 'Warhariicha warhasïndikxï', espanol: 'Los danzantes bailan'),
      FraseCultura(purepecha: 'Kw\'inchikwa sesi', espanol: 'La fiesta es bonita'),
      FraseCultura(purepecha: 'Ji kústakwa kurhangusïnka', espanol: 'Yo escucho el instrumento musical'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji warhasïnka»?',
        opciones: ['Él baila', 'Yo bailo', 'La fiesta es bonita', 'Los danzantes bailan'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «Yo escucho el instrumento musical» en purépecha?',
        opciones: ['Kw\'inchikwa sesi', 'Warhariicha warhasïndikxï', 'Ji kústakwa kurhangusïnka', 'Ima warhasïndi'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «warhani» en purépecha?',
        opciones: ['cantar', 'comer', 'bailar', 'caminar'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'noche-de-muertos',
    titulo: 'La Noche de Muertos en Janitzio',
    subtitulo: 'Una noche de velas para recibir a las ánimas',
    icono: Icons.nights_stay_outlined,
    parrafos: [
      "Janitzio es una isla del lago de Pátzcuaro, en Michoacán, coronada por el monumento a José María Morelos. Cada año, la noche del 1 al 2 de noviembre, la isla se llena de luz: no de focos, sino de miles de velas. Es la Noche de Muertos, que en lengua purépecha se conoce como Animecha Kejtzitakua, que significa “ofrenda para las ánimas”. No es una fiesta de miedo ni de disfraces: para las familias purépechas es un reencuentro. Según la tradición, esa noche las almas de los difuntos regresan por unas horas a convivir con los suyos.",
      "El corazón de la celebración es la velación en el panteón de la isla. Las familias suben a las tumbas de sus seres queridos y las convierten en altares: las cubren de flores de cempasúchil, velas y veladoras, fotografías, pan de muerto, fruta, los platillos y bebidas que le gustaban al difunto y objetos que recuerdan su vida. Ahí se quedan durante la noche, rezando, platicando y acompañando. El Gobierno de Michoacán lo describe así: los panteones se transforman en “altares vivos”, iluminados por miles de velas y envueltos en el aroma del cempasúchil, donde las familias reciben y honran a quienes se adelantaron en el camino.",
      "Las ofrendas tienen su propio lenguaje. En las comunidades purépechas, la ofrenda se llama k'ejtsitakua e incluye frutas de temporada, chayotes, mazorcas, pan de muerto y velas. En algunos altares se levanta la uatsarhukua, un marco de madera adornado con flores del que cuelgan panes, frutas y figuras de azúcar; enfrente se pone una mesa con mantel bordado, una cruz, el retrato de la persona fallecida, agua, sal, flores, velas y copal. Cada elemento es una forma de decir: “te esperábamos, esta sigue siendo tu casa”. La UNESCO explica que, en estas fiestas, las familias esparcen pétalos y colocan velas y ofrendas en el camino de la casa al cementerio para facilitar el regreso de las almas.",
      "¿Y la mariposa monarca? Esto pertenece a la tradición oral purépecha, y así hay que contarlo: como una creencia, no como un hecho. La Comisión Nacional de Áreas Naturales Protegidas (CONANP) recoge que los purépechas consideraban a la mariposa monarca “el alma de los muertos” e interpretaban su llegada como el anuncio de la visita de los difuntos, porque su arribo a los bosques de Michoacán coincide con los días 1 y 2 de noviembre. La ciencia explica la otra parte: cada año, millones de monarcas viajan cerca de 4,500 kilómetros desde Canadá y Estados Unidos para pasar el invierno en los bosques de oyamel de Michoacán y el Estado de México. Que ese viaje termine justo cuando se encienden las velas de las ofrendas es una coincidencia de la naturaleza que la tradición convirtió en un símbolo hermoso: las almas que vuelven a casa.",
      "La Noche de Muertos de Janitzio forma parte de una celebración mucho más grande. En 2008, la UNESCO inscribió las fiestas indígenas dedicadas a los muertos en la Lista Representativa del Patrimonio Cultural Inmaterial de la Humanidad (habían sido proclamadas originalmente en 2003). La UNESCO destaca que en ellas se fusionan ritos prehispánicos con fiestas católicas: dos maneras de ver el mundo que se encontraron en el siglo XVI. Por eso, en Janitzio, entre el olor a copal y cempasúchil, la muerte no significa olvido, sino una oportunidad de reencontrarse con la historia de la familia.",
    ],
    datosCuriosos: [
      "En Santa Fe de la Laguna, otra comunidad purépecha del lago, la creencia local dice que la llegada de las mariposas anuncia los preparativos para recibir a los difuntos: las blancas representan las almas de niñas y niños, y las azules, las de las personas adultas (Secretaría de Cultura de Michoacán).",
      "La mariposa monarca recorre unos 4,000 a 4,500 km en su migración y llega a México en la primera semana de noviembre, justo para la velación (CONANP).",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta: "¿Qué significa Animecha Kejtzitakua?",
        opciones: [
          "Danza de los viejitos",
          "Ofrenda para las ánimas",
          "Canto del lago",
          "Fiesta de la cosecha",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Dónde se realiza la velación de la Noche de Muertos en Janitzio?",
        opciones: [
          "En el monumento a Morelos",
          "En el muelle de Pátzcuaro",
          "En el panteón de la isla, junto a las tumbas",
          "En la plaza del mercado",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿Qué se coloca en las ofrendas sobre las tumbas?",
        opciones: [
          "Solo flores de papel",
          "Cempasúchil, velas, fotos, pan, fruta y comida que le gustaba al difunto",
          "Juguetes y dulces para los visitantes",
          "Únicamente una cruz de madera",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "Según la tradición oral purépecha, ¿qué anunciaba la llegada de la mariposa monarca?",
        opciones: [
          "El inicio de la temporada de pesca",
          "La visita de los difuntos, porque llegaba el 1 y 2 de noviembre",
          "La llegada de las lluvias",
          "El cambio de estación para sembrar",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿En qué año inscribió la UNESCO las fiestas indígenas dedicadas a los muertos en su Lista Representativa del Patrimonio Cultural Inmaterial?",
        opciones: ["2010", "1998", "2020", "2008"],
        correcta: 3,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Chúrikwa sesi', espanol: 'La noche es bonita'),
      FraseCultura(purepecha: 'Ji parakatani exesïnka', espanol: 'Yo veo la mariposa'),
      FraseCultura(purepecha: 'Tsitsiki sesi jásï', espanol: 'La flor es bonita'),
      FraseCultura(purepecha: 'Ji kejtsïtakua úsïnka', espanol: 'Yo hago una ofrenda'),
      FraseCultura(purepecha: 'Kutsi k\'éri', espanol: 'La luna es grande'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Chúrikwa sesi»?',
        opciones: ['Yo veo la mariposa', 'La noche es bonita', 'Yo hago una ofrenda', 'La flor es bonita'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «La luna es grande» en purépecha?',
        opciones: ['Ji kejtsïtakua úsïnka', 'Tsitsiki sesi jásï', 'Kutsi k\'éri', 'Ji parakatani exesïnka'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «parakata» en purépecha?',
        opciones: ['flor', 'luna', 'mariposa', 'ofrenda'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'pirekua',
    titulo: 'La pirekua',
    subtitulo: 'El canto purépecha que guarda la memoria de un pueblo',
    icono: Icons.library_music_outlined,
    parrafos: [
      "En lengua purépecha, pirekua significa “canción”. Pero no es cualquier canción: es el canto tradicional de las comunidades purépechas de Michoacán, un canto noble, nostálgico y sentimental, que se canta por lo general con un ritmo lento, en purépecha, en español o mezclando los dos idiomas. Quienes lo cantan se llaman pirericha —la UNESCO escribe pirériechas—, y son muy respetados por su creatividad y por la manera en que interpretan las canciones antiguas.",
      "La pirekua puede cantarse en solitario, en dúo o en trío, y también con coros, orquestas de cuerda o conjuntos de cuerdas y viento. Sus melodías se basan en los dos ritmos de la música tradicional purépecha: el son (3/8) y el abajeño (6/8). Antes se tocaba sobre todo con guitarras, violín y tololoche; hoy algunos grupos han sumado teclado, guitarra eléctrica y bajo, sin que la tradición desaparezca. Al contrario: como señala la UNAM, es un canto muy cotidiano, que las abuelas y las mamás cantan a los niños, y así se va pasando de generación en generación, de viva voz, sin necesidad de partituras.",
      "¿De qué hablan las pirekuas? De casi todo lo que importa en la vida de una comunidad: el amor y los noviazgos, los acontecimientos históricos, la religión, las ideas sociales y políticas, la geografía de Michoacán, los problemas de la comunidad y hasta consejos para los jóvenes. Sus letras usan mucho los símbolos, como si cada imagen escondiera un segundo significado. Por eso la UNESCO dice que la pirekua es un instrumento de diálogo entre familias y comunidades, y que los pirericha cumplen también una función de mediadores sociales: con una canción expresan sentimientos y comunican a la comunidad las cosas importantes.",
      "Sobre su origen también hay debate, y conviene decirlo. Se dice que este canto viene de la época prehispánica y que se relacionaba con ceremonias y rituales anteriores a la llegada de los españoles. Otras versiones lo vinculan con la época colonial, cuando la evangelización transformó los cantos: ya no se podía cantar a las deidades ni a los gobernantes purépechas, y la música se mezcló con formas hispánicas. La UNESCO resume esa mezcla diciendo que la diversidad de estilos de la pirekua resulta de influencias africanas, europeas y amerindias, con variaciones regionales observadas en 30 de las 165 comunidades purépechas. En todo caso, la pirekua ha sido fundamental para preservar la lengua purépecha: cantando, el pueblo transmite sus valores, su pensamiento y la memoria de su historia.",
      "Ese valor fue reconocido en todo el mundo: en noviembre de 2010, la pirekua fue inscrita por la UNESCO en la Lista Representativa del Patrimonio Cultural Inmaterial de la Humanidad. La UNESCO la describe como una expresión cultural viva, signo de identidad y medio de comunicación para más de cien mil purépechas. Así que cuando escuches una pirekua —por ejemplo La Josefinita, de Zacán, una de las más grabadas y conocidas—, no estás oyendo solo una canción bonita: estás oyendo a un pueblo contarse a sí mismo, en su propia lengua.",
    ],
    datosCuriosos: [
      "La Josefinita, pirekua originaria de Zacán, Michoacán, es una de las composiciones purépechas más grabadas y conocidas en el mundo, y mezcla purépecha y español en su letra (Ciencia UNAM).",
      "La UNESCO observó variaciones regionales de la pirekua en 30 de las 165 comunidades purépechas, y la considera un medio de comunicación para más de cien mil personas.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta: "¿Qué significa pirekua en lengua purépecha?",
        opciones: ["Danza", "Canción", "Lago", "Ofrenda"],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: "¿Cómo se llama a los cantantes de pirekua?",
        opciones: [
          "Petámunis",
          "Maringuías",
          "Pirericha (pirériechas)",
          "Huehues",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta:
            "¿En qué año inscribió la UNESCO la pirekua en la Lista Representativa del Patrimonio Cultural Inmaterial de la Humanidad?",
        opciones: ["2003", "2008", "2010", "2015"],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta:
            "¿Cuáles son los dos ritmos de la música tradicional purépecha en los que se basan las pirekuas?",
        opciones: [
          "El son y el abajeño",
          "La cumbia y el huapango",
          "El vals y la polca",
          "El jarabe y el corrido",
        ],
        correcta: 0,
      ),
      PreguntaCultura(
        pregunta:
            "Además de cantar, ¿qué función cumplen los pirericha según la UNESCO?",
        opciones: [
          "Son los encargados de pescar en el lago",
          "Son mediadores sociales que comunican sentimientos y acontecimientos a la comunidad",
          "Son los jueces de los concursos de artesanías",
          "Son los guardianes del panteón",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji pirésïnka', espanol: 'Yo canto'),
      FraseCultura(purepecha: 'Ima pirésïndi', espanol: 'Él o ella canta'),
      FraseCultura(purepecha: 'Ji ma pirekwa kurhangusïnka', espanol: 'Yo escucho una canción'),
      FraseCultura(purepecha: 'Piréri sétimu jimpo pirésïndi', espanol: 'El cantor canta con la guitarra'),
      FraseCultura(purepecha: 'Pirekwa sesi', espanol: 'La canción es bonita'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji pirésïnka»?',
        opciones: ['Él o ella canta', 'Yo canto', 'El cantor canta con la guitarra', 'Yo escucho una canción'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «La canción es bonita» en purépecha?',
        opciones: ['Piréri sétimu jimpo pirésïndi', 'Ji ma pirekwa kurhangusïnka', 'Pirekwa sesi', 'Ima pirésïndi'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «piréni» en purépecha?',
        opciones: ['bailar', 'escuchar', 'cantar', 'trabajar'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'artesanias',
    titulo: 'Artesanías purépechas',
    subtitulo: 'Manos que dan forma al cobre, la madera y el color',
    icono: Icons.palette_outlined,
    parrafos: [
      "En Michoacán, muchos pueblos se conocen por lo que sus artesanos hacen con las manos. Tres ejemplos muy famosos están en la región purépecha y sus alrededores: el cobre martillado de Santa Clara del Cobre, las guitarras de Paracho y el maque, también llamado laca, de Uruapan. Cada oficio usa un material distinto, pero todos comparten algo: el conocimiento pasa de una generación a otra, muchas veces dentro de la misma familia.",
      "Santa Clara del Cobre es cabecera del municipio de Salvador Escalante. El trabajo del cobre en la zona es anterior a la llegada de los españoles: se han encontrado restos de fundición de los últimos cien años antes de la conquista, en tiempos del Señorío tarasco o purépecha. En 1553 el pueblo recibió el nombre de Santa Clara de los Cobres, y durante la época virreinal el martillado se impulsó para hacer objetos de uso diario. La técnica tradicional parte de un tejo, es decir, un trozo de cobre que se calienta con carbón de pino en un hoyo llamado cendrada. Cuando el metal está al rojo vivo, se toma con tenazas y se martilla hasta darle forma. Así nacen cazos para freír carnitas y dulces, jarras para agua, floreros, candelabros, joyería y miniaturas. Al final la pieza se pule hasta que brilla.",
      "Paracho de Verduzco, en la Meseta Purépecha, es conocido como la Capital Mundial de la Guitarra. Según la Secretaría de Turismo de Michoacán, allí se produce el 98 por ciento de las guitarras que se elaboran en México, y en diciembre de 2020 Paracho fue nombrado Pueblo Mágico. El oficio de laudero —la persona que construye instrumentos de cuerda— requiere paciencia, precisión y buen oído, porque el grosor y el barniz de la madera cambian el sonido. Además de guitarras, en Paracho se hacen violines y otros instrumentos, así como juguetes populares de madera. Sobre el origen exacto de esta tradición hay discusión entre los historiadores: la tradición popular lo atribuye a Vasco de Quiroga, primer obispo de Michoacán en el siglo XVI, pero esa versión no está comprobada por completo y existen otras explicaciones.",
      "En Uruapan se trabaja el maque embutido, una técnica de origen prehispánico para decorar bateas, charolas, cajas, arcones, máscaras y guajes. No es una pintura común: se prepara con la grasa del axe o aje, un insecto, mezclada con tierras finamente molidas y aceites naturales como el de chía o el de chicalote. Primero se cubre la pieza de madera o guaje con varias capas. Después se dibuja el diseño, se recorta una parte con navaja y en ese hueco se embute, es decir, se incrusta, maque de otro color. Esto se repite para cada parte y cada color del dibujo, y al final se pule con algodón. Por la cantidad de materiales y pasos, el Sistema de Información Cultural de la Secretaría de Cultura lo describe como uno de los procesos de laca más complicados y laboriosos de México.",
      "Estos tres oficios siguen vivos, pero también enfrentan retos. En Santa Clara, algunos talleres familiares crecieron y hoy producen en serie para mercados lejanos, lo que cambia la forma de trabajar. En Uruapan, entre los años cincuenta y sesenta del siglo XX escasearon los materiales tradicionales por cambios en el uso de la tierra, y en 1993 y 1994 un intercambio entre artesanos de Guerrero, Michoacán y Chiapas ayudó a recuperar materiales y pigmentos naturales, como el añil para el azul y la grana cochinilla para los rojos y rosados. Cuidar estos oficios es cuidar también la historia y la identidad de los pueblos que los hacen.",
    ],
    datosCuriosos: [
      "La guitarra de Coco tiene raíz parachense: el modelo de la guitarra de la película de Disney-Pixar fue diseñado y elaborado por Germán Vázquez Rubio, laudero nacido en Paracho y radicado en Los Ángeles, California.",
      "Entre los purépechas, el petamuti, un guaje maqueado con piedras semipreciosas que usaba el sacerdote, era un símbolo de poder. Además, en 1983 los artesanos de Santa Clara del Cobre recibieron el primer Premio Nacional de Ciencias y Artes en la rama de Artes y Tradiciones Populares.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta:
            "¿De qué época es el trabajo del cobre en la zona de Santa Clara?",
        opciones: [
          "Comenzó en el siglo XX con las fábricas",
          "Es anterior a la llegada de los españoles",
          "Llegó con los turistas en 2010",
          "Comenzó después de la Independencia",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "En la técnica tradicional del cobre martillado, ¿qué se hace cuando el metal está al rojo vivo?",
        opciones: [
          "Se mete en agua fría y se deja así",
          "Se pinta con maque de colores",
          "Se toma con tenazas y se martilla hasta darle forma",
          "Se corta con una sierra eléctrica",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta:
            "Según la Secretaría de Turismo de Michoacán, ¿qué porcentaje de las guitarras elaboradas en México se produce en Paracho?",
        opciones: [
          "El 25 por ciento",
          "El 50 por ciento",
          "El 75 por ciento",
          "El 98 por ciento",
        ],
        correcta: 3,
      ),
      PreguntaCultura(
        pregunta: "¿Qué es un laudero?",
        opciones: [
          "La persona que construye instrumentos de cuerda",
          "La persona que vende cobre en el mercado",
          "La persona que prepara el maque",
          "La persona que afina pianos en las iglesias",
        ],
        correcta: 0,
      ),
      PreguntaCultura(
        pregunta: "¿Con qué se prepara tradicionalmente el maque de Uruapan?",
        opciones: [
          "Con plástico derretido y pintura en aerosol",
          "Con grasa del insecto axe, tierras molidas y aceites naturales",
          "Con cera de abeja y arena de río solamente",
          "Con barro cocido y esmalte de colores",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji sétimu úsïnka', espanol: 'Yo hago una guitarra'),
      FraseCultura(purepecha: 'Ima ánchikuarhisïndi', espanol: 'Él trabaja'),
      FraseCultura(purepecha: 'Ji jak\'i jimpo ánchikuarhisïnka', espanol: 'Yo trabajo con las manos'),
      FraseCultura(purepecha: 'Sétimu sesi jásï', espanol: 'La guitarra es bonita'),
      FraseCultura(purepecha: 'Ji mayapikwarhu xanharasïnka', espanol: 'Yo camino en el mercado'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji sétimu úsïnka»?',
        opciones: ['Él trabaja', 'Yo hago una guitarra', 'La guitarra es bonita', 'Yo trabajo con las manos'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «Yo camino en el mercado» en purépecha?',
        opciones: ['Sétimu sesi jásï', 'Ji jak\'i jimpo ánchikuarhisïnka', 'Ji mayapikwarhu xanharasïnka', 'Ima ánchikuarhisïndi'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «sétimu» en purépecha?',
        opciones: ['mercado', 'mano', 'guitarra', 'fiesta'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'comida-purepecha',
    titulo: 'Comida purépecha',
    subtitulo: 'El maíz en el centro de la mesa',
    icono: Icons.restaurant_outlined,
    parrafos: [
      "Si hay un ingrediente que manda en la cocina purépecha, es el maíz. No es casualidad: en 2010 la UNESCO inscribió “La cocina tradicional mexicana: una cultura comunitaria, ancestral y viva y el paradigma de Michoacán” en la Lista Representativa del Patrimonio Cultural Inmaterial de la Humanidad. La UNESCO explica que los elementos básicos de este sistema son el maíz, los frijoles y el chile, junto con técnicas como la milpa y la nixtamalización, que es cocer el maíz con agua de cal para aumentar su valor nutritivo. Las corundas, los uchepos, el churipo y el atole de grano muestran cuatro formas distintas de aprovechar ese maíz.",
      "La corunda es un tamal de origen purépecha; en esa lengua se le conoce como khurhúnda. Se hace con masa de maíz blanca batida con manteca de cerdo, leche o agua y sal, y se envuelve en hojas largas de la caña del maíz, no en las hojas que cubren la mazorca. Su forma es su seña más famosa: al doblar y enrollar la hoja, la corunda queda triangular, con seis lados y cinco puntas. Antiguamente el maíz se cocía en cenizas para que soltara el hollejo, la piel del grano, aunque hoy muchas personas lo cuecen en cal. Por lo regular la corunda no lleva relleno: se come acompañada de churipo o de atole, o bañada con salsa verde o roja, queso Cotija o añejo y, a veces, crema y rajas de chile. En días de fiesta sí se preparan corundas rellenas de carne de cerdo o pollo guisados, y se consideran especiales.",
      "El uchepo también es un tamal, pero se prepara en otro momento del maíz: cuando el elote todavía está tierno. Los granos frescos se muelen y se mezclan con leche, nata o crema, azúcar y sal, y la masa se envuelve en hojas frescas de elote. El resultado es un tamal pequeño, suave y ligeramente dulce, aunque no se considera un tamal dulce como los de otras partes del país. Por eso es típico de la temporada de elotes tiernos en Michoacán. Se puede comer solo, pero con frecuencia se sirve con salsa de jitomate o tomate, crema, queso fresco y rajas de chile poblano o chilaca. La diferencia es sencilla de recordar: la corunda usa el grano maduro convertido en masa; el uchepo usa el elote tierno.",
      "El churipo es el compañero de fiesta de las corundas. Su nombre deriva del purépecha churhípu y es un caldo que se cocina con carne de res, chiles rojos y diferentes verduras, como col, garbanzo, papas o zanahorias; algunas versiones llevan xoconostle y pueden combinar res, cerdo y gallina. El Diccionario enciclopédico de la Gastronomía Mexicana lo describe como un platillo especial y de fiesta para los purépechas de Michoacán. En las comunidades se prepara para celebraciones como bodas, bautizos y fiestas patronales, y se sirve caliente, acompañado de corundas en lugar de tortillas. Es un plato para compartir: se cocina en cantidad, para que alcance para la familia y los invitados.",
      "Para tomar, está el atole de grano, una bebida caliente cuyo nombre viene de que los granos de elote quedan enteros o, si se muelen, conservan una textura granulosa. Tiene muchas variedades: en Uruapan se prepara con agua, elote tierno molido con chile verde, anisillo y hojas o guías de calabaza, y resulta una bebida de color verde que se vende y se bebe principalmente durante la Semana Santa. En Pátzcuaro existe una versión parecida llamada atole de granillo. A diferencia de los atoles dulces más conocidos, estas versiones michoacanas son saladas y se acompañan con chile picado. Así, del tamal triangular al caldo de fiesta, la mesa purépecha cuenta la historia de un pueblo que conoce su maíz en todas sus etapas: tierno, maduro, en masa, en caldo y en atole.",
    ],
    datosCuriosos: [
      "Cinco puntas, seis lados: la forma triangular de la corunda no es un adorno, se consigue con los dobleces de la hoja larga de la caña del maíz, y el tamal terminado tiene seis lados y cinco puntas.",
      "Un atole verde y salado: el atole de grano de Uruapan toma su color verde del anisillo y las hojas de calabaza molidos con el elote, y se bebe sobre todo en Semana Santa.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta:
            "¿En qué año inscribió la UNESCO la cocina tradicional mexicana, con el paradigma de Michoacán, como Patrimonio Cultural Inmaterial?",
        opciones: ["En 1991", "En 2000", "En 2010", "En 2020"],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿Cómo se le conoce a la corunda en lengua purépecha?",
        opciones: ["Churhípu", "Khurhúnda", "Petamuti", "Atapakua"],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Cuál es la diferencia principal entre la corunda y el uchepo?",
        opciones: [
          "La corunda es de trigo y el uchepo de arroz",
          "La corunda se fríe y el uchepo se hornea",
          "La corunda usa masa de grano maduro y el uchepo, elote tierno",
          "La corunda es dulce y el uchepo lleva chocolate",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿Qué es el churipo?",
        opciones: [
          "Un caldo de carne con chiles rojos y verduras, típico de fiesta",
          "Un tamal triangular de cinco puntas",
          "Una bebida verde de elote y anisillo",
          "Un dulce de leche con canela",
        ],
        correcta: 0,
      ),
      PreguntaCultura(
        pregunta: "¿Por qué el atole de grano de Uruapan es de color verde?",
        opciones: [
          "Porque lleva colorante artificial",
          "Porque se muele con anisillo y hojas o guías de calabaza",
          "Porque se hace con maíz azul",
          "Porque se sirve en jícaras verdes",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji k\'urhunda t\'iresïnka', espanol: 'Yo como corundas'),
      FraseCultura(purepecha: 'Ji uchepu t\'iresïnka', espanol: 'Yo como uchepos'),
      FraseCultura(purepecha: 'Churhipu sesi', espanol: 'El churipo es rico'),
      FraseCultura(purepecha: 'Marhuatee', espanol: 'Buen provecho'),
      FraseCultura(purepecha: 'Ji tsiri t\'iresïnka', espanol: 'Yo como maíz'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji k\'urhunda t\'iresïnka»?',
        opciones: ['Yo como uchepos', 'Yo como corundas', 'Buen provecho', 'El churipo es rico'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «Yo como maíz» en purépecha?',
        opciones: ['Marhuatee', 'Churhipu sesi', 'Ji tsiri t\'iresïnka', 'Ji uchepu t\'iresïnka'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «t\'ireni» en purépecha?',
        opciones: ['cantar', 'ver', 'comer', 'hacer'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'senor-del-monte',
    titulo: 'El Señor del Monte de Tlalpujahua',
    subtitulo: 'Un Cristo de pasta de caña y la fiesta de tres pueblos',
    icono: Icons.terrain_outlined,
    parrafos: [
      "En el oriente de Michoacán, entre bosques de oyamel y pueblos mineros, está Tlalpujahua de Rayón, un Pueblo Mágico famoso por sus esferas navideñas y por la mina Dos Estrellas. Pero su fiesta más antigua no es la de Navidad: es la del Señor del Monte, un Cristo que se venera en una capilla sobre una pequeña loma de forma piramidal, plantada con altos cedros, al noreste del pueblo. Esa loma ya era un lugar especial mucho antes de que existiera la capilla, porque para los pueblos indígenas los montes y cerros eran puntos de contacto entre lo humano y lo divino.",
      "Tlalpujahua es tierra de encuentro. Según el INAH, la región fue ocupada por los mazahuas y era frontera entre los purépechas y los mexicas; a partir de 1460 quedó bajo el dominio purépecha. Con la conquista llegaron los franciscanos a evangelizar y, en 1558, el descubrimiento de una rica veta de plata convirtió al lugar en Real de Minas. Así, en estos montes se fueron mezclando tres pueblos originarios: mazahuas, otomíes y purépechas, y esa mezcla todavía se ve en sus fiestas.",
      "La imagen del Señor del Monte es un Cristo elaborado con pasta de caña de maíz, la misma técnica indígena ligera de la que ya leíste en otro tema: médula de caña molida con engrudo de orquídea, hueca por dentro. La tradición local cuenta que la imagen llegó en tiempos de Vasco de Quiroga, el primer obispo de Michoacán, y que el ritual en su honor ya se hacía en 1604, primero en una capilla abierta y después en la capilla del siglo XVII que sigue en pie, una de las más antiguas del pueblo. La figura original, que según la tradición data de 1604, hoy se guarda y se conserva sin exponerse al público; en su lugar hay dos Cristos que la sustituyen en la capilla y en las procesiones.",
      "La fiesta grande del Señor del Monte se celebra el lunes y el martes anteriores al Miércoles de Ceniza, en vísperas de la Cuaresma. Se le conoce como Carnaval Mazahua o danza de la fe y el amor, y es una tradición de más de 400 años que reúne a entre cuatro mil y cinco mil danzantes. Aunque se le dice “mazahua”, en realidad se juntan los tres pueblos de la región: mazahuas, otomíes y purépechas. Llegan santiagueros y sonajeros, pastores y pastoras, con capas de terciopelo, coronas y trajes de colores vistosos; algunos cargan pequeños Cristos en vitrinas amarradas a la espalda. Danzan día y noche en los atrios de las capillas, representando enfrentamientos con machetes al ritmo del tambor y la flauta, y le bailan al Cristo para pedirle trabajo, buenas cosechas y lluvia. El martes, todos sacan a su Cristo en procesión por las calles hasta el atrio del Santuario de Nuestra Señora del Carmen. La capilla la cuidan 80 mayordomos, que organizan la fiesta desde principios de enero.",
      "La capilla también guarda una historia de supervivencia. El 27 de mayo de 1937, tras una noche de lluvia intensa, los depósitos de lamas, los desechos de la mina Dos Estrellas, se deslizaron y sepultaron los barrios de El Carmen y La Cuadrilla; murieron unas trescientas personas en la llamada tragedia de las lamas. Muchas familias se refugiaron en lo alto de la capilla del Señor del Monte, que quedó en pie sobre su loma mientras el lodo cubría el pueblo. Desde entonces, para Tlalpujahua, el Señor del Monte es también un símbolo de haber sobrevivido. Y la tradición de estos montes sigue viva todo el año: muy cerca, en Angangueo, cuyo nombre en purépecha se interpreta como “pueblo entre montañas”, también se celebra cada 8 de diciembre a la Inmaculada Concepción, la patrona del pueblo. Entre el carnaval de febrero y las fiestas de diciembre, los montes del oriente michoacano siguen danzando como hace cuatro siglos.",
    ],
    datosCuriosos: [
      "La imagen original del Señor del Monte no se expone al público: está guardada y conservada, y dos Cristos la sustituyen en la capilla y en las procesiones.",
      "La capilla del Señor del Monte la rigen 80 mayordomos, y algunos danzantes llegan a la fiesta cargando pequeños Cristos en vitrinas amarradas a la espalda.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta: "¿De qué material está hecho el Cristo del Señor del Monte?",
        opciones: [
          "De piedra volcánica",
          "De pasta de caña de maíz",
          "De cobre martillado",
          "De madera de parota maciza",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "Según el INAH, ¿qué pueblos se encontraban en la región de Tlalpujahua?",
        opciones: [
          "Mayas, zapotecos y mixtecos",
          "Mazahuas, otomíes y purépechas",
          "Totonacos, huastecos y nahuas",
          "Yaquis, mayos y tarahumaras",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Cuándo se celebra la fiesta grande del Señor del Monte?",
        opciones: [
          "El 8 de diciembre",
          "El 16 de julio",
          "El lunes y martes anteriores al Miércoles de Ceniza",
          "El 2 de noviembre",
        ],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: "¿Desde qué año data la tradición del Señor del Monte?",
        opciones: ["1521", "1604", "1810", "1937"],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Qué pasó en Tlalpujahua el 27 de mayo de 1937?",
        opciones: [
          "Se fundó el Pueblo Mágico",
          "Un deslave de desechos de la mina sepultó barrios del pueblo y la gente se refugió en la capilla",
          "Llegó la imagen del Señor del Monte",
          "Se inauguró la mina Dos Estrellas",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji jwátarhu xanharasïnka', espanol: 'Yo camino en el cerro'),
      FraseCultura(purepecha: 'Ji wanopikwa exesïnka', espanol: 'Yo veo la procesión'),
      FraseCultura(purepecha: 'Ji tiósïorhu uandatsekorhesïnka', espanol: 'Yo rezo en la iglesia'),
      FraseCultura(purepecha: 'Kw\'inchikwa k\'éri', espanol: 'La fiesta es grande'),
      FraseCultura(purepecha: 'Diosï meyamu', espanol: 'Muchas gracias'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji jwátarhu xanharasïnka»?',
        opciones: ['Yo veo la procesión', 'Yo camino en el cerro', 'La fiesta es grande', 'Yo rezo en la iglesia'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «Muchas gracias» en purépecha?',
        opciones: ['Kw\'inchikwa k\'éri', 'Ji tiósïorhu uandatsekorhesïnka', 'Diosï meyamu', 'Ji wanopikwa exesïnka'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «tiósïo» en purépecha?',
        opciones: ['cerro', 'procesión', 'iglesia', 'fiesta'],
        correcta: 2,
      ),
    ],
  ),
  TemaCultura(
    clave: 'virgen-de-la-salud',
    titulo: 'La Virgen de la Salud de Pátzcuaro',
    subtitulo: 'La patrona del pueblo purépecha y su fiesta del 8 de diciembre',
    icono: Icons.church_outlined,
    parrafos: [
      "Cada 8 de diciembre, Pátzcuaro amanece de fiesta. Ese día se celebra a María Inmaculada de la Salud, la Virgen de la Salud, patrona del pueblo purépecha. Desde muy temprano llegan fieles de las comunidades de la región lacustre y de la Meseta Purépecha, muchos con su traje tradicional, para participar en las mañanitas, las procesiones y las ofrendas en su honor.",
      "La imagen de la Virgen es, como los Cristos de los que ya leíste, una obra de pasta de caña de maíz. Fue elaborada hacia 1540 por manos indígenas, por encargo de Vasco de Quiroga, el primer obispo de Michoacán, a quien los purépechas recuerdan como Tata Vasco. La imagen se hizo para el Hospital de Santa Marta, uno de los hospitales-pueblo que Quiroga fundó para atender y organizar a las comunidades indígenas. Que la patrona de los purépechas sea una imagen hecha con la técnica ancestral de la pasta de caña dice mucho: es una devoción católica, pero tallada con manos y materiales purépechas.",
      "Con los siglos, la devoción a la Virgen de la Salud creció por toda la región del lago. Su santuario en Pátzcuaro, hoy Basílica de Nuestra Señora de la Salud, se convirtió en el corazón religioso de los pueblos purépechas. El 8 de diciembre de 1899, la imagen recibió la coronación pontificia, un reconocimiento oficial de la Iglesia a la importancia de esta devoción. Por eso la fecha quedó doblemente marcada: es el día de la Inmaculada Concepción y también el aniversario de la coronación de la Virgen de Pátzcuaro.",
      "La fiesta empieza antes de que salga el sol, con las mañanitas a las cinco de la mañana. Después viene uno de los momentos más especiales del día: la Misa Purépecha en la Basílica, celebrada con las comunidades de la región lacustre y la Meseta, que llegan en traje tradicional, con sus ofrendas y su música. La celebración se vive en purépecha y en español, y convierte a la Basílica en un punto de encuentro de todo el pueblo purépecha, que ese día se reconoce como una sola comunidad alrededor de su patrona.",
      "Otra tradición muy querida de la fiesta es la Danza con la Virgen. Una réplica de la imagen, vestida con traje regional purépecha, sale en procesión y los fieles bailan con ella al ritmo de la banda de viento, desde el Sagrario hasta la Basílica. No es una procesión solemne y callada: es una fiesta con música, baile y alegría, como se celebran las cosas importantes en Michoacán. Así, cada 8 de diciembre, Pátzcuaro le baila a su Virgen de pasta de caña, la misma que manos purépechas hicieron hace casi quinientos años.",
    ],
    datosCuriosos: [
      "La Virgen de la Salud fue coronada pontificiamente un 8 de diciembre, el de 1899: por eso su fiesta grande es ese día.",
      "En la Danza con la Virgen, una réplica de la imagen vestida con traje regional purépecha recorre las calles bailando con los fieles y la banda de viento.",
    ],
    preguntas: [
      PreguntaCultura(
        pregunta: "¿De qué material está hecha la imagen de la Virgen de la Salud?",
        opciones: [
          "De pasta de caña de maíz",
          "De piedra volcánica",
          "De cobre martillado",
          "De madera de cedro maciza",
        ],
        correcta: 0,
      ),
      PreguntaCultura(
        pregunta:
            "¿Quién encargó la imagen de la Virgen de la Salud hacia 1540?",
        opciones: [
          "Nuño de Guzmán",
          "Vasco de Quiroga, Tata Vasco",
          "El gobernante Tariácuri",
          "Hernán Cortés",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Qué se conmemora también cada 8 de diciembre en Pátzcuaro?",
        opciones: [
          "La fundación de la ciudad",
          "La coronación pontificia de la Virgen, en 1899",
          "La llegada de los españoles al lago",
          "La primera Danza de los Viejitos",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta:
            "¿Cómo se llama la misa especial de la fiesta, con comunidades en traje tradicional?",
        opciones: [
          "Misa de gallo",
          "Misa Purépecha",
          "Misa de difuntos",
          "Misa de la cosecha",
        ],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: "¿En qué consiste la Danza con la Virgen?",
        opciones: [
          "En zapatear con máscaras de viejito frente a la Basílica",
          "En bailar con una réplica de la Virgen vestida con traje regional, con banda de viento",
          "En danzar en canoas sobre el lago de Pátzcuaro",
          "En representar una batalla con machetes en el atrio",
        ],
        correcta: 1,
      ),
    ],
    frases: [
      FraseCultura(purepecha: 'Ji tsitsiki kejtsïtasïnka', espanol: 'Yo ofrezco flores'),
      FraseCultura(purepecha: 'Warhitiicha warhasïndikxï', espanol: 'Las mujeres bailan'),
      FraseCultura(purepecha: 'Ji tiósïorhu pirésïnka', espanol: 'Yo canto en la iglesia'),
      FraseCultura(purepecha: 'Ji wanopikwarhu xanharasïnka', espanol: 'Yo camino en la procesión'),
      FraseCultura(purepecha: 'Jucha kw\'inchikwa úsïnkakxï', espanol: 'Nosotros hacemos la fiesta'),
    ],
    preguntasPurepecha: [
      PreguntaCultura(
        pregunta: 'En purépecha, ¿qué significa «Ji tsitsiki kejtsïtasïnka»?',
        opciones: ['Las mujeres bailan', 'Yo ofrezco flores', 'Yo camino en la procesión', 'Yo canto en la iglesia'],
        correcta: 1,
      ),
      PreguntaCultura(
        pregunta: '¿Cómo se dice «Nosotros hacemos la fiesta» en purépecha?',
        opciones: ['Ji wanopikwarhu xanharasïnka', 'Ji tiósïorhu pirésïnka', 'Jucha kw\'inchikwa úsïnkakxï', 'Warhitiicha warhasïndikxï'],
        correcta: 2,
      ),
      PreguntaCultura(
        pregunta: '¿Qué significa «tsitsiki» en purépecha?',
        opciones: ['iglesia', 'fiesta', 'flor', 'procesión'],
        correcta: 2,
      ),
    ],
  ),
];
