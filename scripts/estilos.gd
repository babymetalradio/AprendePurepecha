class_name Estilos
extends RefCounted

## Colores y constructores de controles compartidos por las pantallas.

const FONDO := Color(0.07, 0.13, 0.09)
const PANEL := Color(0.13, 0.23, 0.15)
const TEXTO := Color(0.95, 0.93, 0.85)
const TENUE := Color(0.7, 0.75, 0.68)
const BOTON := Color(0.16, 0.35, 0.2)
const BOTON_HOVER := Color(0.22, 0.45, 0.26)
const BOTON_OFF := Color(0.12, 0.16, 0.12)
const ACENTO := Color(0.45, 0.85, 0.5)


static func margen(padre: Control, lados: int = 24, arriba: int = 24, abajo: int = 24) -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", lados)
	m.add_theme_constant_override("margin_right", lados)
	m.add_theme_constant_override("margin_top", arriba)
	m.add_theme_constant_override("margin_bottom", abajo)
	padre.add_child(m)
	return m


static func etiqueta(texto: String, tamano: int, color: Color, centrado: bool = false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if centrado:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func boton(texto: String, tamano: int = 22) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", tamano)
	b.add_theme_color_override("font_color", TEXTO)
	b.add_theme_color_override("font_disabled_color", TENUE)
	b.add_theme_stylebox_override("normal", _caja(BOTON))
	b.add_theme_stylebox_override("hover", _caja(BOTON_HOVER))
	b.add_theme_stylebox_override("pressed", _caja(ACENTO))
	b.add_theme_stylebox_override("disabled", _caja(BOTON_OFF))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


static func _caja(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(12)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s
