class_name TarjetaPalabra
extends Control

## Tarjeta de una palabra: imagen (si la tiene), palabra en purépecha,
## traducción al español y botón para escuchar el audio.

signal volver

var _palabra: Dictionary = {}
var _imagen_rect: TextureRect
var _sin_imagen: Label
var _palabra_lbl: Label
var _espanol_lbl: Label
var _audio_btn: Button
var _audio: AudioStreamPlayer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_audio = AudioStreamPlayer.new()
	add_child(_audio)
	_construir()


func mostrar(palabra: Dictionary) -> void:
	_palabra = palabra
	_actualizar()
	visible = true


func _construir() -> void:
	var margen := Estilos.margen(self, 24, 24, 24)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 16)
	margen.add_child(caja)

	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 12)
	caja.add_child(barra)

	var atras := Estilos.boton("Atrás", 22)
	atras.custom_minimum_size = Vector2(64, 56)
	atras.pressed.connect(_al_atras)
	barra.add_child(atras)

	var titulo := Estilos.etiqueta("Palabra", 26, Estilos.TEXTO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	barra.add_child(titulo)

	_imagen_rect = TextureRect.new()
	_imagen_rect.custom_minimum_size = Vector2(0, 280)
	_imagen_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagen_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_imagen_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caja.add_child(_imagen_rect)

	_sin_imagen = Estilos.etiqueta("Sin imagen", 18, Estilos.TENUE, true)
	caja.add_child(_sin_imagen)

	_palabra_lbl = Estilos.etiqueta("", 40, Estilos.TEXTO, true)
	caja.add_child(_palabra_lbl)

	_espanol_lbl = Estilos.etiqueta("", 24, Estilos.ACENTO, true)
	caja.add_child(_espanol_lbl)

	var espacio := Control.new()
	espacio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caja.add_child(espacio)

	_audio_btn = Estilos.boton("Escuchar", 24)
	_audio_btn.custom_minimum_size = Vector2(0, 72)
	_audio_btn.pressed.connect(_reproducir)
	caja.add_child(_audio_btn)


func _actualizar() -> void:
	_palabra_lbl.text = str(_palabra.get("purepecha", ""))
	var glosa := str(_palabra.get("espanol", ""))
	if glosa == "":
		glosa = "—"
	_espanol_lbl.text = glosa
	var imagen_rel := ""
	if _palabra.get("imagen") != null:
		imagen_rel = str(_palabra.get("imagen"))
	var textura := Contenido.cargar_imagen(imagen_rel)
	if textura != null:
		_imagen_rect.texture = textura
		_imagen_rect.visible = true
		_sin_imagen.visible = false
	else:
		_imagen_rect.visible = false
		_sin_imagen.visible = true
	var tiene_audio := false
	if _palabra.get("audio") != null and str(_palabra.get("audio")) != "":
		tiene_audio = true
	_audio_btn.disabled = not tiene_audio
	if tiene_audio:
		_audio_btn.text = "Escuchar"
	else:
		_audio_btn.text = "Sin audio"


func _reproducir() -> void:
	if _palabra.get("audio") == null:
		return
	var ruta := str(_palabra.get("audio"))
	if ruta == "":
		return
	var flujo := Contenido.cargar_audio(ruta)
	if flujo == null:
		return
	_audio.stream = flujo
	_audio.play()


func _al_atras() -> void:
	volver.emit()
