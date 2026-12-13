extends Node3D

## Minion de uma lane: segue o caminho até o nexo inimigo e ataca o que aparecer perto.

const Combate = preload("res://systems/combate.gd")
const Pecas = preload("res://systems/pecas.gd")

## Distância em que o minion percebe um inimigo e sai do caminho para atacar.
const PERCEPCAO := 6.0
## Distância mínima entre minions aliados, para não ficarem um dentro do outro.
const ESPACO := 0.8

var equipe := "azul"
var eh_minion := true
var vida_max: int = 120
var vida: int = 120
var vivo := true
var raio := 0.4
var altura := 1.2
var velocidade := 3.0
var alcance := 1.2
var dano: int = 10
var intervalo := 1.0
var recarga := 0.0

## Pontos do chão que o minion percorre, em ordem.
var caminho: Array = []
var proximo := 0
var inimigo = null

var _barra: MeshInstance3D

func configurar(nova_equipe: String, novo_caminho: Array) -> void:
	equipe = nova_equipe
	caminho = novo_caminho
	proximo = 0
	add_to_group("minions")
	add_to_group("time_" + equipe)
	if equipe == "vermelha":
		add_to_group("inimigos")
	var cor := Color(0.25, 0.45, 1.0) if equipe == "azul" else Color(0.9, 0.25, 0.25)
	Pecas.cilindro(self, 0.25, 0.38, 0.7, cor.darkened(0.2), Vector3(0.0, 0.35, 0.0))
	Pecas.esfera(self, 0.26, cor, Vector3(0.0, 0.9, 0.0))
	Pecas.caixa(self, Vector3(0.1, 0.55, 0.1), Color(0.7, 0.7, 0.75), Vector3(0.4, 0.6, -0.15), Vector3(-35.0, 0.0, 0.0))
	_barra = Pecas.caixa(self, Vector3(0.9, 0.1, 0.1), cor, Vector3(0.0, 1.45, 0.0), Vector3.ZERO, true)

func receber_dano(valor: int) -> void:
	if not vivo:
		return
	vida = Combate.aplicar_dano(vida, valor)
	_barra.scale.x = maxf(0.01, float(vida) / float(vida_max))
	if vida <= 0:
		vivo = false
		visible = false
		queue_free()

## Inimigo vivo mais próximo dentro da percepção (ou null).
func escolher_inimigo(candidatos: Array):
	var melhor = null
	var menor: float = PERCEPCAO
	for c in candidatos:
		if not c.vivo:
			continue
		var d: float = Combate.distancia_plana(position, c.position) - float(c.raio)
		if d <= menor:
			menor = d
			melhor = c
	return melhor

## Um passo de jogo. Recebe a lista de inimigos e a de minions aliados.
func agir(inimigos: Array, aliados: Array, delta: float) -> void:
	if not vivo:
		return
	recarga = maxf(0.0, recarga - delta)
	inimigo = escolher_inimigo(inimigos)
	if inimigo != null:
		var alcance_total: float = alcance + float(inimigo.raio)
		if Combate.em_alcance(position, inimigo.position, alcance_total):
			_olhar(inimigo.position)
			if recarga <= 0.0:
				inimigo.receber_dano(dano)
				recarga = intervalo
		else:
			_andar(inimigo.position, delta)
	elif proximo < caminho.size():
		_andar(caminho[proximo], delta)
		if Combate.distancia_plana(position, caminho[proximo]) < 0.3:
			proximo += 1
	_separar(aliados)

func _andar(destino: Vector3, delta: float) -> void:
	_olhar(destino)
	position = position.move_toward(Vector3(destino.x, position.y, destino.z), velocidade * delta)

func _olhar(ponto: Vector3) -> void:
	var d: Vector3 = ponto - position
	if Vector2(d.x, d.z).length() > 0.05:
		rotation.y = atan2(-d.x, -d.z)

func _separar(aliados: Array) -> void:
	for a in aliados:
		if a == self or not a.vivo:
			continue
		var d: Vector3 = position - a.position
		d.y = 0.0
		var dist: float = d.length()
		if dist < ESPACO:
			var direcao: Vector3 = d / dist if dist > 0.001 else Vector3(1.0, 0.0, 0.0)
			position += direcao * (ESPACO - dist) * 0.5

func _physics_process(delta: float) -> void:
	var rival := "vermelha" if equipe == "azul" else "azul"
	agir(get_tree().get_nodes_in_group("time_" + rival), get_tree().get_nodes_in_group("minions").filter(func(m): return m.equipe == equipe), delta)
