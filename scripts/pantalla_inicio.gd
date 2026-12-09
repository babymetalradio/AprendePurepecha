class_name PantallaInicio
extends Control

## Pantalla principal: título y lista de lecciones.

signal leccion_elegida(leccion: Dictionary)

var _datos: Dictionary = {}
var _construido := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


func mostrar(datos: Dictionary) -> void:
	_datos = datos
	if not _construido:
		_construir()
		_construido = true
	visible = true


func _construir() -> void:
	var margen := Estilos.margen(self, 24, 48, 24)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 16)
	margen.add_child(caja)

	caja.add_child(Estilos.etiqueta("Aprende Purépecha", 40, Estilos.TEXTO, true))
	caja.add_child(Estilos.etiqueta("Vocabulario con audio", 20, Estilos.TENUE, true))

	var lecciones: Array = _datos.get("lecciones", [])
	var total := 0
	for leccion in lecciones:
		var l := leccion as Dictionary
		total += (l.get("palabras", []) as Array).size()
	caja.add_child(Estilos.etiqueta("%d palabras en %d lecciones" % [total, lecciones.size()], 18, Estilos.TENUE, true))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caja.add_child(scroll)

	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 12)
	scroll.add_child(lista)

	for leccion in lecciones:
		var l := leccion as Dictionary
		var n := (l.get("palabras", []) as Array).size()
		var boton := Estilos.boton("%d. %s\n%d palabras" % [int(l.get("id", 0)), str(l.get("nombre", "")), n], 22)
		boton.custom_minimum_size = Vector2(0, 76)
		boton.pressed.connect(_al_elegir.bind(l))
		lista.add_child(boton)

	var pie := Estilos.etiqueta('Contenido: "Vamos a aprender Purépecha" (Manuvo, 2016). Solo para aprendizaje personal.', 14, Estilos.TENUE, true)
	caja.add_child(pie)


func _al_elegir(leccion: Dictionary) -> void:
	leccion_elegida.emit(leccion)
