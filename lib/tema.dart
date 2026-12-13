import 'dart:io';

import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'contenido.dart';
import 'progreso.dart';

/// Paleta crema cálido (Fase 4.5, aprobada por Manuel en el mockup):
/// fondo claro tipo papel, tarjetas crema, texto oscuro,
/// acentos verde y ámbar.
const colorFondo = Color(0xFFFAF1DC);
const colorPanel = Color(0xFFFFFAF0);
const colorBoton = Color(0xFF2E7D32);
const colorAcento = Color(0xFF2E7D32);
const colorTexto = Color(0xFF2E2A1E);

/// Texto secundario. Oscurecido en la Fase 8 (antes 0xFF7D7057,
/// 4.3:1 sobre el fondo) para pasar el contraste 4.5:1 de
/// accesibilidad sobre crema: ahora 5.6:1 sobre el fondo y
/// 6.1:1 sobre las tarjetas.
const colorTenue = Color(0xFF6B5E45);
const colorEstrella = Color(0xFFE89B00);
const colorAmbar = Color(0xFFE89B00);
const colorAmbarClaro = Color(0xFFFFD54F);
const colorBorde = Color(0xFFE7D9BA);
const colorTrack = Color(0xFFE7D9BA);
const colorSombra = Color(0x33B89B5A);

/// Color propio de cada lección (por índice), como en el mockup.
const coloresLeccion = <Color>[
  Color(0xFF43A047), // Saludar
  Color(0xFFFF7043), // Familia
  Color(0xFFE89B00), // Cocina
  Color(0xFF1E88E5), // Números
  Color(0xFF66BB6A), // Animales
  Color(0xFFEF5350), // Comida
  Color(0xFFAB47BC), // Partes del cuerpo
  Color(0xFF26A69A), // Vestimenta
  Color(0xFFEC407A), // Fiesta
  Color(0xFF5C6BC0), // Paisaje
  Color(0xFFD81B60), // Colores
  Color(0xFF039BE5), // Clima y tiempo
  Color(0xFFFB8C00), // Verbos
];

/// Contador para reiniciar la app sin cerrarla: al subir, la raíz
/// se reconstruye y vuelve a leer el contenido del disco. Lo usa
/// el botón "Reiniciar la app" tras actualizar el contenido.
final reinicioApp = ValueNotifier<int>(0);

/// Bandera de sesión: true cuando el contenido se actualizó con
/// éxito y todavía no se reinicia la app. Vive fuera de los
/// widgets para que el botón "Reiniciar la app" no desaparezca
/// al cambiar de pestaña ni al reconstruirse la pantalla de
/// Progreso con los datos nuevos.
final contenidoActualizadoEnSesion = ValueNotifier<bool>(false);

Color colorDeLeccion(int indice) =>
    coloresLeccion[indice % coloresLeccion.length];

/// Decoración estándar de tarjeta: crema, borde suave, sombra cálida
/// y esquinas redondeadas grandes.
BoxDecoration decoracionTarjeta({double radio = 20, Color? color}) {
  return BoxDecoration(
    color: color ?? colorPanel,
    borderRadius: BorderRadius.circular(radio),
    border: Border.all(color: colorBorde),
    boxShadow: const [
      BoxShadow(color: colorSombra, blurRadius: 10, offset: Offset(0, 3)),
    ],
  );
}

/// Anillo de avance con porcentaje al centro, como en el mockup.
class AnilloAvance extends StatelessWidget {
  final double fraccion; // 0..1
  final Color color;
  final double tamano;

  const AnilloAvance({
    super.key,
    required this.fraccion,
    required this.color,
    this.tamano = 46,
  });

  @override
  Widget build(BuildContext context) {
    final f = fraccion.clamp(0.0, 1.0);
    return Semantics(
      label: 'Avance: ${(f * 100).round()} por ciento',
      child: ExcludeSemantics(
        child: SizedBox(
          width: tamano,
          height: tamano,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: tamano,
                height: tamano,
                child: CircularProgressIndicator(
                  value: f,
                  strokeWidth: 5,
                  backgroundColor: colorTrack,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              Text(
                '${(f * 100).round()}%',
                style: TextStyle(
                  fontSize: tamano * 0.24,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Encabezado de pantalla: botón Atrás (si hay), título y acciones.
class Encabezado extends StatelessWidget {
  final String titulo;
  final VoidCallback? alVolver;
  final List<Widget> acciones;

  const Encabezado({
    super.key,
    required this.titulo,
    this.alVolver,
    this.acciones = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (alVolver != null) ...[
          Semantics(
            button: true,
            label: 'Atrás',
            child: Material(
              color: colorPanel,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: alVolver,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colorBorde),
                  ),
                  child: const Icon(Icons.arrow_back, color: colorAcento),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: colorTexto,
            ),
          ),
        ),
        ...acciones,
      ],
    );
  }
}

/// Imagen del contenido descargado con tamaño libre.
/// Si el archivo no existe, muestra un recuadro crema con ícono.
class ImagenContenido extends StatefulWidget {
  final String? ruta;
  final double? ancho;
  final double? alto;
  final double radio;
  final IconData iconoRespaldo;

  const ImagenContenido({
    super.key,
    required this.ruta,
    this.ancho,
    this.alto,
    this.radio = 16,
    this.iconoRespaldo = Icons.eco_outlined,
  });

  @override
  State<ImagenContenido> createState() => _ImagenContenidoState();
}

class _ImagenContenidoState extends State<ImagenContenido> {
  File? _archivo;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void didUpdateWidget(ImagenContenido anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.ruta != widget.ruta) _cargar();
  }

  Future<void> _cargar() async {
    final archivo = await Contenido.archivoContenido(widget.ruta);
    if (mounted) setState(() => _archivo = archivo);
  }

  @override
  Widget build(BuildContext context) {
    final archivo = _archivo;
    if (archivo == null) {
      return Container(
        width: widget.ancho,
        height: widget.alto,
        decoration: BoxDecoration(
          color: colorTrack.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(widget.radio),
        ),
        child: Icon(widget.iconoRespaldo, color: colorTenue, size: 40),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radio),
      child: Image.file(
        archivo,
        width: widget.ancho,
        height: widget.alto,
        fit: BoxFit.cover,
      ),
    );
  }
}

/// Miniatura cuadrada de una imagen del contenido descargado.
class Miniatura extends StatelessWidget {
  final String? ruta;
  final double tamano;

  const Miniatura({super.key, required this.ruta, this.tamano = 56});

  @override
  Widget build(BuildContext context) {
    return ImagenContenido(ruta: ruta, ancho: tamano, alto: tamano, radio: 14);
  }
}

/// Fila tocable de una palabra: miniatura, purépecha, español,
/// estrella si es favorita y ✓ si ya se vio.
class FilaPalabra extends StatelessWidget {
  final Palabra palabra;

  /// Texto extra bajo el español, ej. "Lección 3 · Cocina".
  final String? subtitulo;
  final VoidCallback alTocar;

  const FilaPalabra({
    super.key,
    required this.palabra,
    this.subtitulo,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final favorita = Progreso.instancia.esFavorita(palabra.clave);
        final vista = Progreso.instancia.esVista(palabra.clave);
        final partes = [
          if (palabra.espanol.isNotEmpty) palabra.espanol,
          ?subtitulo,
        ];
        return Container(
          decoration: decoracionTarjeta(radio: 18),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: alTocar,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Miniatura(ruta: palabra.imagen),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            palabra.purepecha,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                          if (partes.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              partes.join(' · '),
                              style: const TextStyle(
                                fontSize: 15,
                                color: colorTenue,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (favorita)
                      const Icon(Icons.star, color: colorEstrella, size: 24),
                    if (vista) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check_circle,
                          color: colorAcento, size: 24),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
