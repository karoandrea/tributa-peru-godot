extends RefCounted

const TINTA := Color("#143748")
const PAPEL := Color("#fff1cf")

const SURTIDO := [["Arroz", "Quinua", "Lentejas"], ["Limón", "Lima", "Manzana"], ["Caballa", "Bonito", "Jurel"]]

static func surtir(rng: RandomNumberGenerator) -> Array[String]:
	var nombres: Array[String] = []
	for familia in SURTIDO: nombres.append(familia[rng.randi_range(0,familia.size()-1)])
	return nombres

static func dibujar(lienzo: Control, i: int, p: Vector2, nombre: String = "") -> void:
	match i:
		0:
			lienzo.draw_colored_polygon(PackedVector2Array([p+Vector2(-15,-23),p+Vector2(14,-23),p+Vector2(22,18),p+Vector2(-22,18)]),Color("#e0b480"))
			lienzo.draw_line(p+Vector2(-14,-17),p+Vector2(14,-17),TINTA,3)
			for j in 4: lienzo.draw_line(p+Vector2(-9+j*5,5),p+Vector2(-6+j*5,0),PAPEL,3)
		1:
			lienzo.draw_circle(p,19,Color("#dd715d") if nombre == "Manzana" else Color("#b1c85b"))
			lienzo.draw_line(p+Vector2(0,-16),p+Vector2(12,-25),Color("#568556"),6)
		2:
			lienzo.draw_colored_polygon(PackedVector2Array([p+Vector2(-26,-13),p+Vector2(-26,13),p+Vector2(-9,0)]),Color("#78b4bf"))
			lienzo.draw_circle(p,16,Color("#8ac1c5"))
			lienzo.draw_circle(p+Vector2(7,-4),3,TINTA)
