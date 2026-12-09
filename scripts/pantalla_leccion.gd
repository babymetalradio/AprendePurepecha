class_name PantallaLeccion
extends Control

## Lista de palabras de una lección, con sus intros arriba.

signal palabra_elegida(palabra: Dictionary)
signal volver

var _leccion: Dictionary = {}
var _lista: VBoxContainer
var _titulo: Label


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_construir_cascara()


func mostrar(leccion: Dictionary) -> void:
	_leccion = leccion
	_reconstruir()
	visible = true


func _construir_cascara() -> void:
	var margen := Estilos.margen(self, 24, 24, 24)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	margen.add_child(caja)

	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 12)
	caja.add_child(barra)

	var atras := Estilos.boton("Atrás", 22)
	atras.custom_minimum_size = Vector2(64, 56)
	atras.pressed.connect(_al_atras)
	barra.add_child(atras)

	_titulo = Estilos.etiqueta("", 26, Estilos.TEXTO)
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	barra.add_child(_titulo)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	caja.add_child(scroll)

	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 12)
	scroll.add_child(_lista)


func _reconstruir() -> void:
	for hijo in _lista.get_children():
		hijo.free()
	_titulo.text = "Lección %d · %s" % [int(_leccion.get("id", 0)), str(_leccion.get("nombre", ""))]
	var intros: Array = _leccion.get("intros", [])
	for intro in intros:
		var d := intro as Dictionary
		var panel := PanelContainer.new()
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Estilos.PANEL
		estilo.set_corner_radius_all(10)
		estilo.content_margin_left = 14
		estilo.content_margin_right = 14
		estilo.content_margin_top = 10
		estilo.content_margin_bottom = 10
		panel.add_theme_stylebox_override("panel", estilo)
		var vc := VBoxContainer.new()
		vc.add_theme_constant_override("separation", 2)
		panel.add_child(vc)
		vc.add_child(Estilos.etiqueta(str(d.get("purepecha", "")), 20, Estilos.TEXTO))
		vc.add_child(Estilos.etiqueta(str(d.get("espanol", "")), 17, Estilos.TENUE))
		_lista.add_child(panel)

	var palabras: Array = _leccion.get("palabras", [])
	for palabra in palabras:
		var p := palabra as Dictionary
		var texto := str(p.get("purepecha", ""))
		var glosa := str(p.get("espanol", ""))
		if glosa != "":
			texto += "\n" + glosa
		var boton := Estilos.boton(texto, 20)
		boton.custom_minimum_size = Vector2(0, 72)
		boton.pressed.connect(_al_elegir.bind(p))
		_lista.add_child(boton)


func _al_elegir(palabra: Dictionary) -> void:
	palabra_elegida.emit(palabra)


func _al_atras() -> void:
	volver.emit()
