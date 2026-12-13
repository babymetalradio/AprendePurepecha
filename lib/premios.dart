import 'package:flutter/material.dart'; // ignore: deprecated_member_use

/// Fase 3 del plan: premios. Catálogo de logros y la regla de
/// cuándo corresponde cada uno. El estado (puntos, racha, logros
/// desbloqueados) vive en progreso.dart.

/// Un logro: su clave estable para guardar, título, descripción
/// e ícono para mostrarlo.
class Logro {
  final String clave;
  final String titulo;
  final String descripcion;
  final IconData icono;

  const Logro({
    required this.clave,
    required this.titulo,
    required this.descripcion,
    required this.icono,
  });
}

/// Los 17 logros de la app, en orden de dificultad.
const catalogoLogros = <Logro>[
  Logro(
    clave: 'primera-palabra',
    titulo: 'Primera palabra',
    descripcion: 'Viste tu primera palabra',
    icono: Icons.eco_outlined,
  ),
  Logro(
    clave: '50-palabras',
    titulo: '50 palabras',
    descripcion: 'Viste 50 palabras',
    icono: Icons.menu_book_outlined,
  ),
  Logro(
    clave: '150-palabras',
    titulo: '150 palabras',
    descripcion: 'Viste 150 palabras',
    icono: Icons.library_books_outlined,
  ),
  Logro(
    clave: 'todas-palabras',
    titulo: 'Todas las palabras',
    descripcion: 'Viste todas las palabras',
    icono: Icons.emoji_events_outlined,
  ),
  Logro(
    clave: 'primera-leccion',
    titulo: 'Primera lección',
    descripcion: 'Completaste una lección',
    icono: Icons.school_outlined,
  ),
  Logro(
    clave: '5-lecciones',
    titulo: '5 lecciones',
    descripcion: 'Completaste 5 lecciones',
    icono: Icons.workspace_premium_outlined,
  ),
  Logro(
    clave: 'todas-lecciones',
    titulo: 'Todas las lecciones',
    descripcion: 'Completaste todas las lecciones',
    icono: Icons.military_tech_outlined,
  ),
  Logro(
    clave: 'primera-ronda',
    titulo: 'Primera ronda',
    descripcion: 'Terminaste tu primera ronda de ejercicios',
    icono: Icons.sports_esports_outlined,
  ),
  Logro(
    clave: 'ronda-perfecta',
    titulo: 'Ronda perfecta',
    descripcion: 'Una ronda sin errores',
    icono: Icons.star_outline,
  ),
  Logro(
    clave: '100-puntos',
    titulo: '100 puntos',
    descripcion: 'Juntaste 100 puntos',
    icono: Icons.toll_outlined,
  ),
  Logro(
    clave: '500-puntos',
    titulo: '500 puntos',
    descripcion: 'Juntaste 500 puntos',
    icono: Icons.savings_outlined,
  ),
  Logro(
    clave: '1000-puntos',
    titulo: '1000 puntos',
    descripcion: 'Juntaste 1000 puntos',
    icono: Icons.diamond_outlined,
  ),
  Logro(
    clave: 'racha-3',
    titulo: 'Racha de 3 días',
    descripcion: 'Estudiaste 3 días seguidos',
    icono: Icons.local_fire_department_outlined,
  ),
  Logro(
    clave: 'racha-7',
    titulo: 'Racha de 7 días',
    descripcion: 'Estudiaste una semana seguida',
    icono: Icons.whatshot_outlined,
  ),
  Logro(
    clave: '10-favoritas',
    titulo: '10 favoritas',
    descripcion: 'Guardaste 10 palabras favoritas',
    icono: Icons.favorite_border,
  ),
  Logro(
    clave: 'primer-tema-cultura',
    titulo: 'Primer tema de cultura',
    descripcion: 'Terminaste tu primer tema de cultura',
    icono: Icons.auto_stories_outlined,
  ),
  Logro(
    clave: 'todos-temas-cultura',
    titulo: 'Todos los temas de cultura',
    descripcion: 'Terminaste todos los temas de cultura',
    icono: Icons.museum_outlined,
  ),
];

/// Los números con los que se evalúan los logros.
class Estadisticas {
  final int vistas;
  final int totalPalabras;
  final int leccionesCompletas;
  final int totalLecciones;
  final int favoritas;
  final int puntos;
  final int racha;
  final int rondas;
  final int rondasPerfectas;
  final int temasCultura;
  final int totalTemasCultura;

  const Estadisticas({
    required this.vistas,
    required this.totalPalabras,
    required this.leccionesCompletas,
    required this.totalLecciones,
    required this.favoritas,
    required this.puntos,
    required this.racha,
    required this.rondas,
    required this.rondasPerfectas,
    required this.temasCultura,
    required this.totalTemasCultura,
  });
}

/// Claves de los logros que corresponden con estas estadísticas.
Set<String> logrosQueCorresponden(Estadisticas e) {
  return {
    if (e.vistas >= 1) 'primera-palabra',
    if (e.vistas >= 50) '50-palabras',
    if (e.vistas >= 150) '150-palabras',
    if (e.totalPalabras > 0 && e.vistas >= e.totalPalabras) 'todas-palabras',
    if (e.leccionesCompletas >= 1) 'primera-leccion',
    if (e.leccionesCompletas >= 5) '5-lecciones',
    if (e.totalLecciones > 0 && e.leccionesCompletas >= e.totalLecciones)
      'todas-lecciones',
    if (e.rondas >= 1) 'primera-ronda',
    if (e.rondasPerfectas >= 1) 'ronda-perfecta',
    if (e.puntos >= 100) '100-puntos',
    if (e.puntos >= 500) '500-puntos',
    if (e.puntos >= 1000) '1000-puntos',
    if (e.racha >= 3) 'racha-3',
    if (e.racha >= 7) 'racha-7',
    if (e.favoritas >= 10) '10-favoritas',
    if (e.temasCultura >= 1) 'primer-tema-cultura',
    if (e.totalTemasCultura > 0 && e.temasCultura >= e.totalTemasCultura)
      'todos-temas-cultura',
  };
}
