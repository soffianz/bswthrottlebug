extends Control
## Slowly turning rings behind the title.

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var centre := size * Vector2(0.5, 0.3)
	for ring in [[420.0, Config.MINT, 0.55], [300.0, Config.MINT, -0.4], [170.0, Config.BLUE, 1.4]]:
		var radius: float = ring[0]
		var colour: Color = ring[1]
		var turn: float = _time * ring[2]
		draw_arc(centre, radius, 0, TAU, 96, Color(colour, 0.25), 3.0, true)
		draw_arc(centre, radius, turn, turn + 1.6, 32, colour, 6.0, true)
		var dot := centre + Vector2.from_angle(turn + 1.6) * radius
		draw_circle(dot, 22.0, Color(colour, 0.25))
		draw_circle(dot, 9.0, Color.WHITE)
	var pulse := 1.0 + 0.16 * sin(_time * 2.4)
	draw_circle(centre, 70.0 * pulse, Color(Config.MINT, 0.12))
	draw_circle(centre, 36.0 * pulse, Color(Config.MINT, 0.6))
	draw_circle(centre, 16.0 * pulse, Color.WHITE)
