extends CharacterBody3D

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")

## Velocidade em metros por segundo.
@export var velocidade: float = 6.0
## Alcance do ataque básico, em metros.
@export var alcance_ataque: float = 2.0
## Dano de cada ataque.
@export var dano_ataque: int = 20
## Segundos entre um ataque e outro.
@export var intervalo_ataque: float = 0.8

## O herói usa a posição local: ele é filho direto da cena principal, que fica na
## origem, então local e global são iguais (e dá para testar sem a cena na árvore).
var alvo := Vector3.ZERO
var movendo := false

## Inimigo que o herói está perseguindo e atacando (ou null).
var inimigo = null
var recarga := 0.0

func _ready() -> void:
	alvo = position

## Manda o herói andar até um ponto do chão (limitado ao mapa). Cancela o ataque.
func mover_para(ponto: Vector3) -> void:
	inimigo = null
	var limitado: Vector3 = Movimento.limitar_ao_mapa(ponto)
	alvo = Vector3(limitado.x, position.y, limitado.z)
	movendo = true

## Manda o herói perseguir e atacar um inimigo.
func atacar(novo) -> void:
	if novo == null or not novo.vivo:
		return
	inimigo = novo
	movendo = false

func _physics_process(delta: float) -> void:
	recarga = maxf(0.0, recarga - delta)
	if inimigo != null:
		if not is_instance_valid(inimigo) or not inimigo.vivo:
			inimigo = null
			movendo = false
		else:
			_perseguir_e_atacar(delta)
			return
	if not movendo:
		return
	var direcao: Vector3 = alvo - position
	if direcao.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-direcao.x, -direcao.z), 12.0 * delta)
	position = Movimento.proximo_passo(position, alvo, velocidade, delta)
	if position.distance_to(alvo) < 0.01:
		position = alvo
		movendo = false

func _perseguir_e_atacar(delta: float) -> void:
	var olhar: Vector3 = inimigo.position - position
	if olhar.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-olhar.x, -olhar.z), 12.0 * delta)
	if not Combate.em_alcance(position, inimigo.position, alcance_ataque):
		var destino := Vector3(inimigo.position.x, position.y, inimigo.position.z)
		position = Movimento.proximo_passo(position, destino, velocidade, delta)
		alvo = position
	elif recarga <= 0.0:
		inimigo.receber_dano(dano_ataque)
		recarga = intervalo_ataque
