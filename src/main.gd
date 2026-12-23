extends Control

# Toute la géométrie flottante de cet écran appartient au rendu.
const INK := Color("10252c")
const GOLD := Color("ffcd83")
const PAPER := Color("fff0d3")
var credits := false


func _ready() -> void:
	resized.connect(queue_redraw)


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	elif event.is_action_pressed("ui_accept"):
		credits = not credits
		queue_redraw()


func _box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


func _hill(y: float, amplitude: float, phase: float, color: Color) -> void:
	var points := PackedVector2Array([Vector2(0, 720)])
	for x in range(0, 1281, 8):
		var height := sin(x * 0.008 + phase) + 0.45 * sin(x * 0.017 + phase)
		points.append(Vector2(x, y + height * amplitude))
	points.append(Vector2(1280, 720))
	draw_colored_polygon(points, color)


func _tower(x: float, y: float, w: float) -> void:
	_box(x, y, w, 590 - y, INK)
	_box(x - 4, y, w + 8, 9, INK)
	var peak := Vector2(x + w / 2, y - w)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 8, y), peak, Vector2(x + w + 8, y)
	]), INK)
	draw_line(peak, peak - Vector2(0, 42), INK, 3)
	draw_colored_polygon(PackedVector2Array([
		peak + Vector2(0, -42), peak + Vector2(42, -38),
		peak + Vector2(32, -31), peak + Vector2(42, -23), peak + Vector2(0, -26)
	]), Color("a33829"))
	for i in [0.3, 0.65]:
		_box(x + w * i, y + 22, 4, 14, GOLD)


func _line(value: String, y: float, pixels: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(86, y), value,
		HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, color)


func landscape() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	var scale_factor := minf(size.x / 1280.0, size.y / 720.0)
	draw_set_transform((size - Vector2(1280, 720) * scale_factor) / 2,
		0, Vector2.ONE * scale_factor)
	for i in range(180):
		_box(0, i * 4, 1280, 4, Color("153441").lerp(Color("ffad63"), i / 160.0))
	draw_circle(Vector2(990, 322), 158, GOLD)
	_hill(441, 41, 3.2, Color("ae6950"))
	_hill(485, 48, 0.7, Color("664957"))
	_hill(524, 30, 2.4, Color("30414a"))
	_box(790, 442, 400, 190, INK)
	for x in range(790, 1190, 24):
		_box(x, 431, 14, 14, INK)
	_tower(804, 380, 54)
	_tower(925, 300, 87)
	_tower(1019, 352, 56)
	_tower(1133, 392, 48)
	# La porte, les créneaux et les pins sont des silhouettes originales.
	var arch := Color("754f41")
	draw_circle(Vector2(962, 512), 28, arch)
	_box(934, 512, 56, 100, arch)
	for x in range(940, 990, 10):
		_box(x, 480, 4, 38, INK)
	for x in [887, 907, 1040, 1060, 1080, 1100]:
		_box(x, 474, 4, 16, GOLD)
	for x in [63, 117, 129, 188, 346, 424, 448, 650, 699, 713, 739, 1220, 1253]:
		var h: int = 86 + (x * 37) % 52
		for i in range(3):
			var y: int = 570 - h + i * 30
			var w := 17 + 6 * i
			draw_colored_polygon(PackedVector2Array([
				Vector2(x, y), Vector2(x - w, y + 71), Vector2(x + w, y + 71)
			]), INK)
		_box(x - 3, 680 - h, 6, 70, INK)
	for bird in [Vector2(674, 211), Vector2(719, 185), Vector2(753, 225)]:
		for side in [-1, 1]:
			draw_polyline(PackedVector2Array([
				bird, bird + Vector2(side * 7, -6), bird + Vector2(side * 16, -7)
			]), INK, 2.5, true)
	_hill(571, 23, 0.2, INK)


func _draw() -> void:
	landscape()
	_line("M 4    /    P A U S E", 114, 16, GOLD)
	if credits:
		_line("Crédits", 235, 62, PAPER)
		_line("Moteur Godot 4  ·  Licence MIT", 308, 25, PAPER)
		_line("godotengine.org/license", 353, 22, GOLD)
		_line("Illustration originale dessinée par le jeu", 404, 21, PAPER)
	else:
		_line("Les Marches", 236, 76, PAPER)
		_line("d’Ambre", 326, 90, PAPER)
		_box(90, 361, 100, 3, GOLD)
		_line("Stratégie en temps réel", 411, 26, PAPER)
		_line("I    Villageois sans tâche", 461, 18, PAPER)
		_line("F2    Musique      F3    Bruitages", 497, 18, PAPER)
	_line("ENTRÉE    " + ("Retour" if credits else "Crédits"), 657, 20, GOLD)
	_line("F1    Reprendre la marche", 691, 18, PAPER)
