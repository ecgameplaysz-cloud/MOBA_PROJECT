extends Node3D

const Movimento = preload("res://systems/movimento.gd")

@onready var camera: Camera3D = $Camera
@onready var heroi = $Heroi
@onready var marcador: MeshInstance3D = $Marcador

var deslocamento_camera := Vector3.ZERO

func _ready() -> void:
	$Versao.text = "MOBA_PROJECT %s - toque no chão para mover" % ProjectSettings.get_setting("application/config/version")
	deslocamento_camera = camera.global_position - heroi.global_position

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventScreenTouch and evento.pressed:
		_ir_para(evento.position)
	elif evento is InputEventScreenDrag:
		_ir_para(evento.position)
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		_ir_para(evento.position)
	elif evento is InputEventMouseMotion and (evento.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_ir_para(evento.position)

## Converte o toque na tela em um ponto do chão e manda o herói para lá.
func _ir_para(posicao_tela: Vector2) -> void:
	var origem: Vector3 = camera.project_ray_origin(posicao_tela)
	var direcao: Vector3 = camera.project_ray_normal(posicao_tela)
	var ponto = Movimento.ponto_no_chao(origem, direcao)
	if ponto == null:
		return
	heroi.mover_para(ponto)
	marcador.global_position = Vector3(heroi.alvo.x, 0.02, heroi.alvo.z)
	marcador.visible = true

func _process(delta: float) -> void:
	var desejada: Vector3 = heroi.global_position + deslocamento_camera
	camera.global_position = camera.global_position.lerp(desejada, minf(1.0, 8.0 * delta))
	if marcador.visible and not heroi.movendo:
		marcador.visible = false
