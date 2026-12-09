class_name PantallaDescarga
extends Control

## Pantalla del primer uso: descarga el paquete de contenido (ZIP),
## lo extrae a user://contenido/ y avisa cuando queda listo.

signal lista

var _http: HTTPRequest
var _estado: Label
var _barra: ProgressBar
var _boton: Button
var _descargando := false
var _redirecciones := 0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_http = HTTPRequest.new()
	add_child(_http)
	_http.request_completed.connect(_al_completar)
	_construir()


func _process(_delta: float) -> void:
	if _descargando:
		var bajados := _http.get_downloaded_bytes()
		var total := _http.get_body_size()
		if total > 0:
			_barra.max_value = total
			_barra.value = bajados
			_estado.text = "Descargando… %s MB de %s MB" % [String.num(bajados / 1048576.0, 1), String.num(total / 1048576.0, 1)]
		else:
			_estado.text = "Descargando… %s MB" % String.num(bajados / 1048576.0, 1)


func _construir() -> void:
	var margen := Estilos.margen(self, 28, 80, 60)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 18)
	margen.add_child(caja)

	var titulo := Estilos.etiqueta("Aprende\nPurépecha", 44, Estilos.TEXTO, true)
	caja.add_child(titulo)

	var descripcion := Estilos.etiqueta("Para aprender necesitas el paquete de contenido: palabras, audios e imágenes (unos 14 MB). Se descarga una sola vez y queda guardado en tu teléfono.", 20, Estilos.TENUE, true)
	caja.add_child(descripcion)

	_barra = ProgressBar.new()
	_barra.min_value = 0
	_barra.max_value = 100
	_barra.value = 0
	_barra.custom_minimum_size = Vector2(0, 26)
	_barra.show_percentage = false
	_barra.visible = false
	caja.add_child(_barra)

	_estado = Estilos.etiqueta("", 18, Estilos.TENUE, true)
	caja.add_child(_estado)

	_boton = Estilos.boton("Descargar contenido", 22)
	_boton.custom_minimum_size = Vector2(0, 64)
	_boton.pressed.connect(_empezar_descarga)
	caja.add_child(_boton)


func _empezar_descarga() -> void:
	_boton.disabled = true
	_boton.text = "Descargando…"
	_barra.visible = true
	_estado.text = "Conectando…"
	_descargando = true
	_redirecciones = 0
	_pedir(Contenido.URL_ZIP)


func _pedir(url: String) -> void:
	var err := _http.request(url)
	if err != OK:
		_mostrar_error("No se pudo iniciar la descarga.")


func _al_completar(resultado: int, codigo: int, cabeceras: PackedStringArray, cuerpo: PackedByteArray) -> void:
	_descargando = false
	# GitHub redirige la descarga del release (302 a release-assets);
	# HTTPRequest no sigue redirecciones solo, hay que pedir el destino.
	if codigo in [301, 302, 303, 307, 308] and _redirecciones < 5:
		var destino := ""
		for c in cabeceras:
			if c.to_lower().begins_with("location:"):
				destino = c.substr(9).strip_edges()
		if destino != "":
			_redirecciones += 1
			_descargando = true
			_estado.text = "Conectando…"
			_pedir(destino)
			return
		_mostrar_error("Redirección sin destino (HTTP " + str(codigo) + ").")
		return
	if resultado != HTTPRequest.RESULT_SUCCESS:
		_mostrar_error("La descarga falló (resultado " + str(resultado) + "). Revisa tu internet.")
		return
	if codigo != 200:
		_mostrar_error("La descarga falló (HTTP " + str(codigo) + ").")
		return
	if cuerpo.is_empty():
		_mostrar_error("La descarga llegó vacía.")
		return
	_estado.text = "Extrayendo contenido…"
	_barra.visible = false
	await get_tree().process_frame
	var zip := FileAccess.open(Contenido.RUTA_ZIP, FileAccess.WRITE)
	if zip == null:
		_mostrar_error("No se pudo guardar el paquete descargado.")
		return
	zip.store_buffer(cuerpo)
	zip.close()
	if not Contenido.extraer_zip(Contenido.RUTA_ZIP):
		_mostrar_error("El paquete llegó incompleto. Inténtalo de nuevo.")
		return
	DirAccess.remove_absolute(Contenido.RUTA_ZIP)
	_estado.text = "¡Listo!"
	lista.emit()


func _mostrar_error(mensaje: String) -> void:
	_descargando = false
	_barra.visible = false
	_estado.text = mensaje
	_boton.disabled = false
	_boton.text = "Reintentar descarga"
