extends Node
## Guardado independiente de la Tarea 2 para no sobrescribir el progreso del Nivel 1.
const PATH := "user://tributa_tarea2.json"
const RutaT2 := "user://tributa_tarea2_clon.json"
const ETAPAS := ["res://regiones/selva/escenas/selva.tscn", "res://scenes/viaje_jaguar.tscn",
	"res://scenes/sierra.tscn", "res://scenes/viaje_condor.tscn", "res://scenes/camino_costa.tscn",
	"res://scenes/bodega_t2.tscn", "res://esenas/mundo.tscn", "res://scenes/tesoro.tscn"]
const AVATARES := ["mateo", "clarita"]
const PRECIOS := {"letrero": 20, "toldos": 35, "vitrina": 50}
var mejoras: Array[String] = []

func comprar_mejora(id: String) -> bool:
	if not PRECIOS.has(id) or id in mejoras or monedas < PRECIOS[id]: return false
	monedas -= int(PRECIOS[id])
	mejoras.append(id)
	guardar()
	return true

var hojas: Array[String] = []
var libro: CanvasLayer
var partida := 0
var hay_partida := false
var obra := ""
var seleccion_inicial := false
var etapa := 0
var personaje: String = "mateo"
var monedas: int = 0
var estrellas: int = 0
var fondo: int = 0
var camino_completado: bool = false
var bodega_completada: bool = false
var puntuacion_comprobantes: int = 0

func archivo_regional(original: String) -> String:
	return original if partida == 0 else original.get_basename() + "_%d.json" % partida

func nueva_partida(id: String) -> void:
	mejoras.clear()
	hojas.clear()
	partida += 1
	personaje = id
	etapa = 0
	obra = ""
	monedas = 0
	estrellas = 0
	fondo = 0
	camino_completado = false
	bodega_completada = false
	puntuacion_comprobantes = 0
	GameState.reiniciar()
	guardar()

func guardar() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"mejoras": mejoras, "hojas": hojas, "apertura": GameState.apertura, "semilla_costa": GameState.semilla,
			"partida": partida, "ruta_version": 2, "obra": obra, "etapa": etapa, "personaje": personaje, "monedas": monedas,
			"estrellas": estrellas, "fondo": fondo,
			"camino_completado": camino_completado,
			"bodega_completada": bodega_completada,
			"puntuacion_comprobantes": puntuacion_comprobantes
		}))
		f.close()
		hay_partida = true

func cargar() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if not data is Dictionary:
		return
	hay_partida = true
	hojas.clear()
	if data.get("hojas") is Array:
		for id in data.hojas:
			if id in preload("res://scripts/libro_campo.gd").PAGINAS and id not in hojas: hojas.append(id)
	mejoras.clear()
	if data.get("mejoras") is Array:
		for id in data.mejoras:
			if id in PRECIOS and id not in mejoras: mejoras.append(id)
	partida = maxi(0, int(data.get("partida", 0)))
	etapa = clampi(int(data.get("etapa", 0)), 0, ETAPAS.size() - 1)
	if int(data.get("ruta_version", 1)) == 1:
		etapa = [0, 4, 5, 6, 2][clampi(etapa, 0, 4)]
	GameState.apertura = clampi(int(data.get("apertura", 2 if etapa > 6 else 0)), 0, 2)
	GameState.semilla = int(data.get("semilla_costa", GameState.semilla))
	obra = str(data.get("obra", ""))
	personaje = str(data.get("personaje", "mateo"))
	if not AVATARES.has(personaje):
		personaje = "mateo"
	monedas = int(data.get("monedas", 0))
	estrellas = int(data.get("estrellas", 0))
	fondo = int(data.get("fondo", 0))
	camino_completado = bool(data.get("camino_completado", false))
	bodega_completada = bool(data.get("bodega_completada", false))
	puntuacion_comprobantes = int(data.get("puntuacion_comprobantes", 0))

func _ready() -> void:
	cargar()
	get_tree().scene_changed.connect(instalar_libro)

func instalar_libro() -> void:
	var mundo := get_tree().current_scene
	var ruta := mundo.scene_file_path
	var region := ""
	if ruta == ETAPAS[0]: region = "Selva"
	elif ruta == ETAPAS[2]: region = "Sierra"
	elif ruta in [ETAPAS[4],ETAPAS[5],ETAPAS[6],"res://esenas/tienda.tscn","res://esenas/casa.tscn"]: region = "Costa"
	if region.is_empty(): return
	libro = preload("res://scripts/libro_campo.gd").new()
	get_tree().root.add_child(libro)
	libro.configurar(mundo,region)
	mundo.tree_exiting.connect(retirar_libro, CONNECT_ONE_SHOT)

func retirar_libro() -> void:
	if is_instance_valid(libro):
		if libro.velo.visible: libro.alternar()
		libro.hide()
		libro.queue_free()
		libro = null

func interviene(quien: String, consejo: String) -> void:
	if is_instance_valid(libro): libro.decir(quien,consejo)

func avanzar(destino: int) -> void:
	etapa = maxi(etapa, destino)
	guardar()
	get_tree().change_scene_to_file(ETAPAS[destino])
