/// Frases clave en purépecha por lección (Fase 6).
///
/// Construidas con vocabulario verificado de la app y patrones
/// atestiguados; ver frases-lecciones.md en la meta del proyecto.
/// El audio va en el contenido descargable:
/// `audio/frases/<clave>-<número>.mp3` (desde 1).
class FraseLeccion {
  final String purepecha;
  final String espanol;

  const FraseLeccion({required this.purepecha, required this.espanol});
}

/// Frases de una lección, con la clave usada en los audios.
class FrasesDeLeccion {
  final String clave;
  final List<FraseLeccion> frases;

  const FrasesDeLeccion({required this.clave, required this.frases});
}

/// Frases por id de lección de contenido.json.
const frasesPorLeccion = <int, FrasesDeLeccion>{
  1: FrasesDeLeccion(
    clave: 'saludar',
    frases: [
      FraseLeccion(purepecha: '¡Na erantsku!', espanol: 'Buenos días'),
      FraseLeccion(
        purepecha: '¡Na chúsku!',
        espanol: 'Buenas tardes / buenas noches',
      ),
      FraseLeccion(
        purepecha: 'Ji arhikwasïnka Manuel',
        espanol: 'Yo me llamo Manuel',
      ),
      FraseLeccion(
        purepecha: 'Jucha uandajperasïnkakxï',
        espanol: 'Nosotros nos saludamos',
      ),
      FraseLeccion(purepecha: 'Diosï meyamu', espanol: 'Muchas gracias'),
    ],
  ),
  2: FrasesDeLeccion(
    clave: 'familia',
    frases: [
      FraseLeccion(
        purepecha: 'Juchinio anapuecha k\'éri',
        espanol: 'Mi familia es grande',
      ),
      FraseLeccion(
        purepecha: 'Juchiiti náanti sesi',
        espanol: 'Mi mamá es buena',
      ),
      FraseLeccion(
        purepecha: 'Juchiiti táati ánchikuarhisïndi',
        espanol: 'Mi papá trabaja',
      ),
      FraseLeccion(
        purepecha: 'Náanti k\'éri pirésïndi',
        espanol: 'La abuela canta',
      ),
      FraseLeccion(
        purepecha: 'Juchiiti mími k\'éri warhasïndi',
        espanol: 'Mi hermano mayor baila',
      ),
    ],
  ),
  3: FrasesDeLeccion(
    clave: 'cocina',
    frases: [
      FraseLeccion(
        purepecha: 'Ji t\'irekwa úntskwarhu ánchikuarhisïnka',
        espanol: 'Yo trabajo en la cocina',
      ),
      FraseLeccion(
        purepecha: 'Ji porhechi exesïnka',
        espanol: 'Yo veo la olla',
      ),
      FraseLeccion(
        purepecha: 'Ji jak\'i jimpo t\'irekwa úsïnka',
        espanol: 'Yo hago comida con la mano',
      ),
      FraseLeccion(
        purepecha: 'Parhats\'ïtarakwa k\'éri',
        espanol: 'La mesa es grande',
      ),
      FraseLeccion(
        purepecha: 'Ji itsïmatarakwa exesïnka',
        espanol: 'Yo veo el vaso',
      ),
    ],
  ),
  4: FrasesDeLeccion(
    clave: 'numeros',
    frases: [
      FraseLeccion(
        purepecha: 'Ji jak\'i jimpo miiusïnka',
        espanol: 'Yo cuento con la mano',
      ),
      FraseLeccion(purepecha: 'Ma, tsimani, tanimu', espanol: 'Uno, dos, tres'),
      FraseLeccion(purepecha: 'T\'ámu ka yúmu', espanol: 'Cuatro y cinco'),
      FraseLeccion(
        purepecha: 'Jucha miiusïnkakxï',
        espanol: 'Nosotros contamos',
      ),
      FraseLeccion(purepecha: 'Ma ekwatse ka yúmu', espanol: 'Veinticinco'),
    ],
  ),
  5: FrasesDeLeccion(
    clave: 'animales',
    frases: [
      FraseLeccion(purepecha: 'Ji wíchu exesïnka', espanol: 'Yo veo el perro'),
      FraseLeccion(purepecha: 'Misiku sapichu', espanol: 'El gato es pequeño'),
      FraseLeccion(purepecha: 'Tárhechu pirésïndi', espanol: 'El gallo canta'),
      FraseLeccion(
        purepecha: 'Ji kwíni kurhangusïnka',
        espanol: 'Yo escucho el pájaro',
      ),
      FraseLeccion(
        purepecha: 'Axuni jwátarhu xanharasïndi',
        espanol: 'El venado camina en el campo',
      ),
    ],
  ),
  6: FrasesDeLeccion(
    clave: 'comida',
    frases: [
      FraseLeccion(
        purepecha: 'Ji t\'irekwa t\'iresïnka',
        espanol: 'Yo como comida',
      ),
      FraseLeccion(
        purepecha: 'Ji kupanta t\'iresïnka',
        espanol: 'Yo como aguacate',
      ),
      FraseLeccion(purepecha: 'T\'atsïni sesi', espanol: 'El frijol es bueno'),
      FraseLeccion(
        purepecha: 'Ji tiriapu exesïnka',
        espanol: 'Yo veo el elote',
      ),
      FraseLeccion(purepecha: 'Marhuatee', espanol: 'Buen provecho'),
    ],
  ),
  7: FrasesDeLeccion(
    clave: 'partes-del-cuerpo',
    frases: [
      FraseLeccion(
        purepecha: 'Juchiiti jak\'i k\'éri',
        espanol: 'Mi mano es grande',
      ),
      FraseLeccion(
        purepecha: 'Juchiiti éskwa sesi jásï',
        espanol: 'Mi ojo es bonito',
      ),
      FraseLeccion(
        purepecha: 'Ji jantsiri jimpo xanharasïnka',
        espanol: 'Yo camino con los pies',
      ),
      FraseLeccion(
        purepecha: 'Kánharhikwa sesi jásï',
        espanol: 'La cara es bonita',
      ),
      FraseLeccion(
        purepecha: 'Ji penchumekwa jimpo t\'iresïnka',
        espanol: 'Yo como con la boca',
      ),
    ],
  ),
  8: FrasesDeLeccion(
    clave: 'vestimenta',
    frases: [
      FraseLeccion(purepecha: 'Ji xukuparhantasïnka', espanol: 'Yo me visto'),
      FraseLeccion(
        purepecha: 'Warhitiicha xukuparhantasïndikxï',
        espanol: 'Las mujeres se visten',
      ),
      FraseLeccion(
        purepecha: 'Káts\'ïkwa sesi jásï',
        espanol: 'El sombrero es bonito',
      ),
      FraseLeccion(
        purepecha: 'Ji kw\'arhachi exesïnka',
        espanol: 'Yo veo los huaraches',
      ),
      FraseLeccion(
        purepecha: 'Wanenkwa sesi jásï',
        espanol: 'La blusa o guanengo es bonita',
      ),
    ],
  ),
  9: FrasesDeLeccion(
    clave: 'fiesta',
    frases: [
      FraseLeccion(
        purepecha: 'Jucha kw\'inchikwarhu warhasïnkakxï',
        espanol: 'Nosotros bailamos en la fiesta',
      ),
      FraseLeccion(
        purepecha: 'Ji chararakwa exesïnka',
        espanol: 'Yo veo el castillo',
      ),
      FraseLeccion(
        purepecha: 'Ji ch\'anarakwa exesïnka',
        espanol: 'Yo veo el juguete',
      ),
      FraseLeccion(
        purepecha: 'Kústakwa sesi',
        espanol: 'El instrumento musical es bueno',
      ),
      FraseLeccion(
        purepecha: 'Tata Diosï k\'éri',
        espanol: 'La imagen religiosa es grande',
      ),
    ],
  ),
  10: FrasesDeLeccion(
    clave: 'paisaje',
    frases: [
      FraseLeccion(purepecha: 'Jurhiata k\'éri', espanol: 'El sol es grande'),
      FraseLeccion(
        purepecha: 'Ji anhatapu exesïnka',
        espanol: 'Yo veo el árbol',
      ),
      FraseLeccion(purepecha: 'Ji yorhekwa exesïnka', espanol: 'Yo veo el río'),
      FraseLeccion(
        purepecha: 'Jucha iretarhu xanharasïnkakxï',
        espanol: 'Nosotros caminamos en el pueblo',
      ),
      FraseLeccion(
        purepecha: 'Tsitsikit sesi jásï',
        espanol: 'La flor es bonita',
      ),
    ],
  ),
  11: FrasesDeLeccion(
    clave: 'colores',
    frases: [
      FraseLeccion(
        purepecha: 'Tsitsikit charhapiti jásï',
        espanol: 'La flor es roja',
      ),
      FraseLeccion(
        purepecha: 'Káts\'ïkwa turhipiti jásï',
        espanol: 'El sombrero es negro',
      ),
      FraseLeccion(
        purepecha: 'Anhatapu xurhapiti jásï',
        espanol: 'El árbol es verde',
      ),
      FraseLeccion(
        purepecha: 'Auanda tsïrangeti jásï',
        espanol: 'El cielo es azul',
      ),
      FraseLeccion(
        purepecha: 'Ji tsïpambiti wanenkwa exesïnka',
        espanol: 'Yo veo la blusa amarilla',
      ),
    ],
  ),
  12: FrasesDeLeccion(
    clave: 'clima',
    frases: [
      FraseLeccion(purepecha: 'Iásï ts\'irakua', espanol: 'Hoy hace frío'),
      FraseLeccion(purepecha: 'Iásï aparhikua', espanol: 'Hoy hace calor'),
      FraseLeccion(
        purepecha: 'Ji kutsi exesïnka',
        espanol: 'Yo veo la luna',
      ),
      FraseLeccion(purepecha: 'Pauani janisïndi', espanol: 'Mañana llueve'),
      FraseLeccion(
        purepecha: 'Erendipakua sesi jásï',
        espanol: 'El amanecer es bonito',
      ),
    ],
  ),
  13: FrasesDeLeccion(
    clave: 'verbos',
    frases: [
      FraseLeccion(
        purepecha: 'Ji pirésïnka ka uarhasïnka',
        espanol: 'Yo canto y bailo',
      ),
      FraseLeccion(
        purepecha: 'Jucha jorhenguarhisïnkakxï',
        espanol: 'Nosotros aprendemos',
      ),
      FraseLeccion(purepecha: 'Ji karasïnka', espanol: 'Yo escribo'),
      FraseLeccion(
        purepecha: 'Warhitiicha terekurhisïndikxï',
        espanol: 'Las mujeres ríen',
      ),
      FraseLeccion(
        purepecha: 'Ji xanharasïnka ka uiriasïnka',
        espanol: 'Yo camino y corro',
      ),
    ],
  ),
};
