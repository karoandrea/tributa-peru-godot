extends Node
## Guardado independiente de la Tarea 2 para no sobrescribir el progreso del Nivel 1.
const PATH := "user://tributa_tarea2.json"
const RutaT2 := "user://tributa_tarea2_clon.json"
const ETAPAS := ["res://regiones/selva/escenas/selva.tscn", "res://scenes/viaje_jaguar.tscn",
	"res://scenes/sierra.tscn", "res://scenes/viaje_condor.tscn", "res://scenes/camino_costa.tscn",
	"res://scenes/bodega_t2.tscn", "res://esenas/mundo.tscn", "res://scenes/tesoro.tscn"]
const AVATARES := ["mateo", "clarita"]
const PRECIOS := {"tapiz": 20, "maceta": 15, "alfombra": 30, "letrero": 20, "toldos": 35, "vitrina": 50}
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
	segundos = 0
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
			"negocio": GameState.resumen(), "mejoras": mejoras, "hojas": hojas, "apertura": GameState.apertura, "semilla_costa": GameState.semilla,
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
	GameState.restaurar(data.get("negocio",{}))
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
	process_mode = Node.PROCESS_MODE_ALWAYS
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

const REGIONALES := ["user://tributa_peru_selva_v1.json","user://tributa_peru_tres_amigos_partida.json"]
const RANURA := "user://tributa_recuerdo_%d.json"
var segundos := 0.0

func _process(delta: float) -> void:
	var escena := get_tree().current_scene
	if not hay_partida or escena == null or escena.scene_file_path == "res://main.tscn": return
	segundos += delta
	if segundos >= 240:
		segundos = 0
		if escena.has_method("persist"): escena.persist()
		if escena.has_method("save_game"): escena.save_game()
		guardar_punto()

func leer_json(ruta: String) -> Dictionary:
	if not FileAccess.file_exists(ruta): return {}
	var valor = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return valor if valor is Dictionary else {}

func guardar_punto() -> void:
	guardar()
	var datos := leer_json(PATH)
	if datos.is_empty(): return
	var regionales := {}
	for ruta in REGIONALES:
		var regional := leer_json(archivo_regional(ruta))
		if not regional.is_empty(): regionales[ruta] = regional
	var ranura := 0
	var menor := INF
	for i in 3:
		var tiempo := float(leer_json(RANURA % i).get("tiempo",0))
		if tiempo < menor:
			menor = tiempo
			ranura = i
	var f := FileAccess.open(RANURA % ranura,FileAccess.WRITE)
	if f:
		var marca := "%s · %s" % [personaje.capitalize(),["Selva","Jaguar","Sierra","Cóndor","Camino","Bodega","Costa","Final"][etapa]]
		if etapa == 6: marca += " · M%d D%d" % [GameState.mes,GameState.dia]
		f.store_string(JSON.stringify({"tiempo":Time.get_unix_time_from_system(),"titulo":marca,"principal":datos,"regionales":regionales}))

func recuperar_punto(i: int) -> bool:
	var copia := leer_json(RANURA % i)
	if not copia.has("principal"): return false
	var datos: Dictionary = copia.principal
	# Otra rama de progreso conserva los archivos de la partida anterior.
	datos.partida = maxi(partida,int(datos.partida))+1
	for ruta in REGIONALES:
		if copia.regionales.has(ruta):
			var f := FileAccess.open(ruta.get_basename()+"_%d.json" % int(datos.partida),FileAccess.WRITE)
			if not f: return false
			f.store_string(JSON.stringify(copia.regionales[ruta]))
			f.close()
	var principal := FileAccess.open(PATH,FileAccess.WRITE)
	if not principal: return false
	principal.store_string(JSON.stringify(datos))
	principal.close()
	cargar()
	segundos = 0
	return true

func avanzar(destino: int) -> void:
	etapa = maxi(etapa, destino)
	guardar_punto()
	get_tree().change_scene_to_file(ETAPAS[destino])
