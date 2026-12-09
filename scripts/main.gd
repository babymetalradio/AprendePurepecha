extends Control

## PROBE v3: la 1.0.2 sigue en negro, así que se prueba el paso
## sospechoso: la llamada _contenido.cargar() (estática sobre el
## recurso del script) y se replica el _ready de v1.0.2 con registro.

var _log: Label
var _lineas: Array[String] = []
var _descarga: Control
var _inicio: Control
var _leccion: Control
var _tarjeta: Control
var _contenido: GDScript


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var capa := CanvasLayer.new()
	capa.layer = 10
	add_child(capa)
	var panel := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.75)
	estilo.content_margin_left = 12
	estilo.content_margin_right = 12
	estilo.content_margin_top = 8
	estilo.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", estilo)
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	capa.add_child(panel)
	_log = Label.new()
	_log.add_theme_font_size_override("font_size", 18)
	_log.add_theme_color_override("font_color", Color(1, 1, 1))
	_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_log)
	_agregar("PROBE v3 (app 1.0.2): inicio")
	_contenido = load("res://scripts/contenido.gd")
	_agregar("load contenido: " + ("OK" if _contenido != null else "FALLO"))
	var d1: Dictionary = _contenido.cargar()
	_agregar("cargar(): OK vacio=" + ("SI" if d1.is_empty() else "NO"))
	var d2: Dictionary = _cargar_inline()
	_agregar("inline: OK vacio=" + ("SI" if d2.is_empty() else "NO"))
	_descarga = _crear("res://scripts/pantalla_descarga.gd", "descarga")
	if _descarga == null:
		return
	_descarga.lista.connect(_al_contenido_listo)
	_agregar("descarga connect: OK")
	_inicio = _crear("res://scripts/pantalla_inicio.gd", "inicio")
	if _inicio == null:
		return
	_inicio.leccion_elegida.connect(_al_elegir_leccion)
	_agregar("inicio connect: OK")
	_leccion = _crear("res://scripts/pantalla_leccion.gd", "leccion")
	if _leccion == null:
		return
	_leccion.palabra_elegida.connect(_al_elegir_palabra)
	_leccion.volver.connect(_al_volver_inicio)
	_agregar("leccion connect: OK")
	_tarjeta = _crear("res://scripts/tarjeta_palabra.gd", "tarjeta")
	if _tarjeta == null:
		return
	_tarjeta.volver.connect(_al_volver_leccion)
	_agregar("tarjeta connect: OK")
	_mostrar(_descarga)
	_agregar("mostrar descarga: OK")
	_agregar("PROBE v3: FIN")


func _agregar(linea: String) -> void:
	_lineas.append(linea)
	_log.text = "\n".join(_lineas)


func _cargar_inline() -> Dictionary:
	if not FileAccess.file_exists("user://contenido/contenido.json"):
		return {}
	var archivo := FileAccess.open("user://contenido/contenido.json", FileAccess.READ)
	if archivo == null:
		return {}
	var texto := archivo.get_as_text()
	archivo.close()
	var datos = JSON.parse_string(texto)
	if typeof(datos) != TYPE_DICTIONARY:
		return {}
	return datos


func _crear(ruta: String, nombre: String) -> Control:
	var cls = load(ruta)
	if cls == null:
		_agregar(nombre + ": FALLO load")
		return null
	var p = cls.new()
	if p == null:
		_agregar(nombre + ": FALLO new")
		return null
	p.visible = false
	add_child(p)
	_agregar(nombre + ": OK")
	return p


func _mostrar(pantalla: Control) -> void:
	for hijo in get_children():
		if hijo is Control:
			hijo.visible = false
	pantalla.visible = true


func _al_contenido_listo() -> void:
	_agregar("senial: contenido listo")


func _al_elegir_leccion(_leccion: Dictionary) -> void:
	_agregar("senial: leccion elegida")


func _al_elegir_palabra(_palabra: Dictionary) -> void:
	_agregar("senial: palabra elegida")


func _al_volver_inicio() -> void:
	_agregar("senial: volver inicio")


func _al_volver_leccion() -> void:
	_agregar("senial: volver leccion")
