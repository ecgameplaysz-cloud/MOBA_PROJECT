extends CharacterBody3D

const Movimento = preload("res://systems/movimento.gd")

## Velocidade em metros por segundo.
@export var velocidade: float = 6.0

## O herói usa a posição local: ele é filho direto da cena principal, que fica na
## origem, então local e global são iguais (e dá para testar sem a cena na árvore).
var alvo := Vector3.ZERO
var movendo := false

func _ready() -> void:
	alvo = position

## Manda o herói andar até um ponto do chão (limitado ao mapa).
func mover_para(ponto: Vector3) -> void:
	var limitado: Vector3 = Movimento.limitar_ao_mapa(ponto)
	alvo = Vector3(limitado.x, position.y, limitado.z)
	movendo = true

func _physics_process(delta: float) -> void:
	if not movendo:
		return
	var direcao: Vector3 = alvo - position
	if direcao.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-direcao.x, -direcao.z), 12.0 * delta)
	position = Movimento.proximo_passo(position, alvo, velocidade, delta)
	if position.distance_to(alvo) < 0.01:
		position = alvo
		movendo = false
