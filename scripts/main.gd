extends Control

## Controlador principal: descarga de contenido, inicio, lección y tarjeta.

var _datos: Dictionary = {}
var _leccion_actual: Dictionary = {}
var _descarga: PantallaDescarga
var _inicio: PantallaInicio
var _leccion: PantallaLeccion
var _tarjeta: TarjetaPalabra


func _ready() -> void:
	_descarga = PantallaDescarga.new()
	_descarga.visible = false
	_descarga.lista.connect(_al_contenido_listo)
	add_child(_descarga)

	_inicio = PantallaInicio.new()
	_inicio.visible = false
	_inicio.leccion_elegida.connect(_al_elegir_leccion)
	add_child(_inicio)

	_leccion = PantallaLeccion.new()
	_leccion.visible = false
	_leccion.palabra_elegida.connect(_al_elegir_palabra)
	_leccion.volver.connect(_al_volver_inicio)
	add_child(_leccion)

	_tarjeta = TarjetaPalabra.new()
	_tarjeta.visible = false
	_tarjeta.volver.connect(_al_volver_leccion)
	add_child(_tarjeta)

	_datos = Contenido.cargar()
	if _datos.is_empty():
		_mostrar(_descarga)
	else:
		_inicio.mostrar(_datos)
		_mostrar(_inicio)


func _mostrar(pantalla: Control) -> void:
	for hijo in get_children():
		if hijo is Control:
			hijo.visible = false
	pantalla.visible = true


func _al_contenido_listo() -> void:
	_datos = Contenido.cargar()
	if _datos.is_empty():
		return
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
	_mostrar(_inicio)


func _al_volver_leccion() -> void:
	_mostrar(_leccion)
