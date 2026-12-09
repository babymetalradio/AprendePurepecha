class_name Contenido
extends RefCounted

## Maneja el paquete de contenido (contenido.json + audios + imágenes)
## que la app descarga en el primer uso a user://contenido/.

const URL_ZIP := "https://github.com/babymetalradio/AprendePurepecha/releases/download/v1.0/contenido.zip"
const DIR_CONTENIDO := "user://contenido"
const RUTA_JSON := "user://contenido/contenido.json"
const RUTA_ZIP := "user://contenido.zip"


static func existe() -> bool:
	return FileAccess.file_exists(RUTA_JSON)


static func cargar() -> Dictionary:
	if not FileAccess.file_exists(RUTA_JSON):
		return {}
	var archivo := FileAccess.open(RUTA_JSON, FileAccess.READ)
	if archivo == null:
		return {}
	var texto := archivo.get_as_text()
	archivo.close()
	var datos = JSON.parse_string(texto)
	if typeof(datos) != TYPE_DICTIONARY:
		return {}
	return datos


static func extraer_zip(ruta_zip: String) -> bool:
	var lector := ZIPReader.new()
	var err := lector.open(ruta_zip)
	if err != OK:
		return false
	# FileAccess no crea carpetas: asegurar la raíz antes de escribir.
	DirAccess.make_dir_recursive(DIR_CONTENIDO)
	var archivos := lector.get_files()
	for entrada in archivos:
		if entrada.ends_with("/"):
			continue
		var datos := lector.read_file(entrada)
		var destino := DIR_CONTENIDO + "/" + entrada
		var carpeta := destino.get_base_dir()
		if carpeta != "" and carpeta != DIR_CONTENIDO:
			DirAccess.make_dir_recursive(carpeta)
		var salida := FileAccess.open(destino, FileAccess.WRITE)
		if salida == null:
			lector.close()
			return false
		salida.store_buffer(datos)
		salida.close()
	lector.close()
	return FileAccess.file_exists(RUTA_JSON)


static func cargar_audio(relativa: String) -> AudioStreamMP3:
	if relativa == "":
		return null
	var ruta := DIR_CONTENIDO + "/" + relativa
	if not FileAccess.file_exists(ruta):
		return null
	return AudioStreamMP3.load_from_file(ruta)


static func cargar_imagen(relativa: String) -> Texture2D:
	if relativa == "":
		return null
	var ruta := DIR_CONTENIDO + "/" + relativa
	if not FileAccess.file_exists(ruta):
		return null
	var imagen := Image.new()
	if imagen.load_from_file(ruta) != OK:
		return null
	return ImageTexture.create_from_image(imagen)
