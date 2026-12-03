extends Node

enum Resultado { NORMAL, COBRO, GAME_OVER, VICTORIA, TURNO_PENDIENTE }

const DIAS_POR_MES = 3
const MESES_PARA_GANAR = 3
const CLIENTES_POR_DIA = 3
const NUM_NPCS_TRIVIA = 4


var dinero = 100
var dia = 1
var mes = 1
enum Apertura { SIN_RUC, CON_RUC, ABIERTA }
var apertura := Apertura.SIN_RUC
var semilla: int = randi()
var compras := 0

func azar_costa(serie: int, indice: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([semilla, serie, indice])
	return rng

func objetivo_apertura() -> String:
	return "SUNAT" if apertura == Apertura.SIN_RUC else "Municipalidad"

func acreditar(paso: int) -> void:
	if apertura != paso or apertura == Apertura.ABIERTA: return
	apertura += 1
	RutaT2.guardar()
var stock = 2
var cobro_mes = 180
var ventas_hoy = 0
var recibos_hoy: Array[Vector2i] = []
var motivo_fin = ""
var trivia_hecha_hoy = false

# Para que el jugador aparezca bien al cambiar de escena
var tiene_spawn = false
var spawn_pos = Vector2.ZERO

func vender(precio: int, pago: int = -1) -> bool:
	if apertura != Apertura.ABIERTA or stock <= 0 or ventas_hoy >= CLIENTES_POR_DIA:
		return false
	stock -= 1
	ventas_hoy += 1
	var recibido := precio if pago < 0 else pago
	recibos_hoy.append(Vector2i(recibido, recibido - precio))
	dinero += precio
	return true

func comprar(cantidad, costo) -> bool:
	if cantidad < 1 or cantidad > 2 or stock + cantidad > 3 or dinero < costo:
		return false
	dinero -= costo
	stock += cantidad
	compras += 1
	return true

func pasar_dia() -> Resultado:
	if ventas_hoy < CLIENTES_POR_DIA: return Resultado.TURNO_PENDIENTE
	ventas_hoy = 0
	recibos_hoy.clear()
	trivia_hecha_hoy = false  
	dia += 1
	if dia <= DIAS_POR_MES:
		return Resultado.NORMAL

	# Fin de mes: viene el cobrador
	if dinero < cobro_mes:
		motivo_fin = "No tenías dinero para pagar los arbitrios a la municipalidad.\nNecesitabas S/ %d y solo tenías S/ %d." % [cobro_mes, dinero]
		return Resultado.GAME_OVER
	dinero -= cobro_mes
	dia = 1
	mes += 1
	if mes > MESES_PARA_GANAR:
		motivo_fin = "Pagaste todos tus arbitrios a tiempo durante %d meses." % MESES_PARA_GANAR
		return Resultado.VICTORIA
	return Resultado.COBRO

func reiniciar():
	apertura = Apertura.SIN_RUC
	semilla = randi()
	compras = 0
	dinero = 100
	dia = 1
	mes = 1
	stock = 2
	cobro_mes = 180
	ventas_hoy = 0
	recibos_hoy.clear()
	motivo_fin = ""
	tiene_spawn = false
	trivia_hecha_hoy = false

func resumen() -> Dictionary:
	var recibos := []
	for r in recibos_hoy: recibos.append([r.x,r.y])
	return {"dinero":dinero,"stock":stock,"dia":dia,"mes":mes,"compras":compras,"ventas":ventas_hoy,"recibos":recibos,"trivia":trivia_hecha_hoy}

func restaurar(datos: Dictionary) -> void:
	dinero = int(datos.get("dinero",100))
	stock = int(datos.get("stock",2))
	dia = clampi(int(datos.get("dia",1)),1,3)
	mes = clampi(int(datos.get("mes",1)),1,3)
	compras = int(datos.get("compras",0))
	recibos_hoy.clear()
	for r in datos.get("recibos",[]):
		if r is Array and r.size()==2: recibos_hoy.append(Vector2i(int(r[0]),int(r[1])))
	ventas_hoy = recibos_hoy.size()
	trivia_hecha_hoy = datos.get("trivia",false)
	tiene_spawn = false

func npc_trivia_activo() -> int:
	return (dia - 1) % NUM_NPCS_TRIVIA
