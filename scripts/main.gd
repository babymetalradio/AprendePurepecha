extends Control

## PROBE v1: diagnostico de pantalla negra. Dibuja un overlay naranja
## y prueba cargar cada script del proyecto con load(), reportando OK/FALLO.
## NO es la app real; se reemplaza por main.gd original cuando se halle el fallo.

var _estado: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fondo := ColorRect.new()
	fondo.color = Color(1.0, 0.55, 0.1)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	_estado = Label.new()
	_estado.text = "PROBE v1: MAIN CORRE\nProbando scripts..."
	_estado.add_theme_font_size_override("font_size", 26)
	_estado.add_theme_color_override("font_color", Color(0, 0, 0))
	_estado.set_anchors_preset(Control.PRESET_FULL_RECT)
	_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_estado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_estado)
	_probar.call_deferred()


func _probar() -> void:
	var lineas: Array[String] = []
	_agregar(lineas, "PROBE v1: MAIN CORRE")
	var rutas := {
		"contenido.gd": "res://scripts/contenido.gd",
		"estilos.gd": "res://scripts/estilos.gd",
		"pantalla_descarga.gd": "res://scripts/pantalla_descarga.gd",
		"pantalla_inicio.gd": "res://scripts/pantalla_inicio.gd",
		"pantalla_leccion.gd": "res://scripts/pantalla_leccion.gd",
		"tarjeta_palabra.gd": "res://scripts/tarjeta_palabra.gd",
	}
	for nombre in rutas:
		var s = load(rutas[nombre])
		_agregar(lineas, nombre + (": OK" if s != null else ": FALLO"))
	var cls = load("res://scripts/pantalla_descarga.gd")
	if cls == null:
		_agregar(lineas, "instancia PantallaDescarga: sin script")
		return
	var p = cls.new()
	if p == null:
		_agregar(lineas, "instancia PantallaDescarga: FALLO")
		return
	_agregar(lineas, "instancia PantallaDescarga: OK")
	add_child(p)
	_agregar(lineas, "add_child PantallaDescarga: OK")


func _agregar(lineas: Array[String], linea: String) -> void:
	lineas.append(linea)
	_estado.text = "\n".join(lineas)
