extends Control

signal movimento(direcao: Vector2)

var direcao := Vector2.ZERO
var raio_base := 110.0
var raio_knob := 42.0
var indice_touch := -1

func _ready() -> void:
	custom_minimum_size = Vector2(raio_base * 2.0, raio_base * 2.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch:
		if evento.pressed:
			indice_touch = evento.index
			_atualizar(evento.position)
			accept_event()
		elif evento.index == indice_touch:
			indice_touch = -1
			_atualizar(Vector2.ZERO)
			accept_event()
	elif evento is InputEventScreenDrag and evento.index == indice_touch:
		_atualizar(evento.position)
		accept_event()
	elif evento is InputEventMouseButton:
		if evento.button_index == MOUSE_BUTTON_LEFT:
			if evento.pressed:
				indice_touch = 0
				_atualizar(evento.position)
			else:
				indice_touch = -1
				_atualizar(Vector2.ZERO)
			accept_event()
	elif evento is InputEventMouseMotion and indice_touch == 0:
		_atualizar(evento.position)
		accept_event()

func _atualizar(posicao: Vector2) -> void:
	var centro: Vector2 = size * 0.5
	if posicao == Vector2.ZERO:
		direcao = Vector2.ZERO
	else:
		direcao = (posicao - centro).limit_length(raio_base - raio_knob)
		direcao /= raio_base - raio_knob
	movimento.emit(direcao)
	queue_redraw()

func _draw() -> void:
	var centro: Vector2 = size * 0.5
	draw_circle(centro, raio_base, Color(0.05, 0.08, 0.12, 0.62))
	draw_circle(centro + direcao * (raio_base - raio_knob), raio_knob, Color(0.55, 0.75, 1.0, 0.82))
