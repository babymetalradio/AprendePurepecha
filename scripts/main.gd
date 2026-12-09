extends Control

## Pantalla principal: crea las pantallas y decide entre descarga o inicio.
## Usa load() en vez de nombres de clase globales: en el export de Android
## el script de la escena principal no resuelve class_name (pantalla negra v1.0.0).
## La prueba v2 confirmó que este camino sí corre completo en el teléfono.

var _descarga: Control
var _inicio: Control
var _leccion: Control
var _tarjeta: Control
var _datos: Dictionary = {}
var _leccion_actual: Dictionary = {}
var _contenido: GDScript


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_contenido = load("res://scripts/contenido.gd")
	_descarga = _crear("res://scripts/pantalla_descarga.gd")
	_inicio = _crear("res://scripts/pantalla_inicio.gd")
	_leccion = _crear("res://scripts/pantalla_leccion.gd")
	_tarjeta = _crear("res://scripts/tarjeta_palabra.gd")
	if _descarga == null or _inicio == null or _leccion == null or _tarjeta == null:
		_mostrar_fallo("No se pudo cargar una pantalla de la app.")
		return
	_descarga.lista.connect(_al_contenido_listo)
	_inicio.leccion_elegida.connect(_al_elegir_leccion)
	_leccion.palabra_elegida.connect(_al_elegir_palabra)
	_leccion.volver.connect(_al_volver_inicio)
	_tarjeta.volver.connect(_al_volver_leccion)
	_datos = _contenido.cargar()
	if _datos.is_empty():
		_mostrar(_descarga)
	else:
		_inicio.mostrar(_datos)
		_mostrar(_inicio)


func _crear(ruta: String) -> Control:
	var cls = load(ruta)
	if cls == null:
		return null
	var p = cls.new()
	if p == null:
		return null
	p.visible = false
	add_child(p)
	return p


func _mostrar_fallo(mensaje: String) -> void:
	var l := Label.new()
	l.text = mensaje
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)


func _mostrar(pantalla: Control) -> void:
	for hijo in get_children():
		if hijo is Control:
			hijo.visible = false
	pantalla.visible = true


func _al_contenido_listo() -> void:
	_datos = _contenido.cargar()
	_inicio.mostrar(_datos)
	_mostrar(_inicio)


func _al_elegir_leccion(leccion: Dictionary) -> void:
	_leccion_actual = leccion
	_leccion.mostrar(leccion)
	_mostrar(_leccion)


func _al_elegir_palabra(palabra: Dictionary) -> void:
	_tarjeta.mostrar(palabra)
	_mostrar(_tarjeta)


func _al_volver_inicio() -> void:
	_inicio.mostrar(_datos)
	_mostrar(_inicio)


func _al_volver_leccion() -> void:
	_leccion.mostrar(_leccion_actual)
	_mostrar(_leccion)
