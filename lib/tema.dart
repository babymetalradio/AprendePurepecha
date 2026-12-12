import 'dart:io';

import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'contenido.dart';
import 'progreso.dart';

/// Colores de la app (verde oscuro con acento verde claro).
const colorFondo = Color(0xFF122117);
const colorPanel = Color(0xFF213A26);
const colorBoton = Color(0xFF295933);
const colorAcento = Color(0xFF73D980);
const colorTexto = Color(0xFFF2EED9);
const colorTenue = Color(0xFFB3BFAD);
const colorEstrella = Color(0xFFFFD54F);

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
          SizedBox(
            width: 72,
            height: 56,
            child: ElevatedButton(
              onPressed: alVolver,
              child: const Text('Atrás', style: TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
        ),
        ...acciones,
      ],
    );
  }
}

/// Miniatura cuadrada de una imagen del contenido descargado.
/// Si la palabra no tiene imagen, muestra un recuadro tenue.
class Miniatura extends StatefulWidget {
  final String? ruta;
  final double tamano;

  const Miniatura({super.key, required this.ruta, this.tamano = 56});

  @override
  State<Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<Miniatura> {
  File? _archivo;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void didUpdateWidget(Miniatura anterior) {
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
        width: widget.tamano,
        height: widget.tamano,
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.eco_outlined,
          color: colorTenue,
          size: widget.tamano * 0.45,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.file(
        archivo,
        width: widget.tamano,
        height: widget.tamano,
        fit: BoxFit.cover,
      ),
    );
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
        return Material(
          color: colorPanel,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: alTocar,
            borderRadius: BorderRadius.circular(14),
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
        );
      },
    );
  }
}
