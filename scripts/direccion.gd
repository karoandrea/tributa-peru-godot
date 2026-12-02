extends RefCounted

static func paso(tecla: Key) -> Vector2i:
	match tecla:
		KEY_LEFT, KEY_A: return Vector2i.LEFT
		KEY_RIGHT, KEY_D: return Vector2i.RIGHT
		KEY_UP, KEY_W: return Vector2i.UP
		KEY_DOWN, KEY_S: return Vector2i.DOWN
	return Vector2i.ZERO

static func indice(actual: int, dir: Vector2i, columnas: int, cantidad: int) -> int:
	if actual < 0: return 0
	var salto := dir.x if dir.x else dir.y * (columnas if columnas < cantidad else 1)
	return posmod(actual + salto,cantidad)

static func navegar(grupo: Node, tecla: Key) -> bool:
	var dir := paso(tecla)
	var foco := grupo.get_viewport().gui_get_focus_owner() as Button
	if dir == Vector2i.ZERO:
		if tecla in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and foco and grupo.is_ancestor_of(foco) and not foco.disabled:
			foco.pressed.emit()
			return true
		return false
	var disponibles: Array[Button] = []
	for n in grupo.find_children("*","Button",true,false):
		if n.is_visible_in_tree() and not n.disabled:
			n.focus_mode = Control.FOCUS_ALL
			disponibles.append(n)
	if disponibles.is_empty(): return false
	var destino := disponibles[0]
	if foco in disponibles:
		var lado := SIDE_RIGHT if dir.x > 0 else SIDE_LEFT if dir.x < 0 else SIDE_BOTTOM if dir.y > 0 else SIDE_TOP
		var vecino := foco.find_valid_focus_neighbor(lado)
		destino = vecino if vecino in disponibles else disponibles[posmod(disponibles.find(foco)+dir.x+dir.y,disponibles.size())]
	destino.grab_focus()
	return true
