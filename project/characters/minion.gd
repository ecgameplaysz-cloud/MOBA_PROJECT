extends Node3D

## Minion de uma lane: segue o caminho até o nexo inimigo e ataca o que aparecer perto.

const Combate = preload("res://systems/combate.gd")
const Pecas = preload("res://systems/pecas.gd")
const Modelos = preload("res://systems/modelos.gd")
const Efeitos = preload("res://systems/efeitos.gd")

## Distância em que o minion percebe um inimigo e sai do caminho para atacar.
const PERCEPCAO := 6.0
## Distância mínima entre minions aliados, para não ficarem um dentro do outro.
const ESPACO := 0.8

var equipe := "azul"
var eh_minion := true
var vida_max: int = 120
var vida: int = 120
var defesa_fisica := 8.0
var defesa_magica := 0.0
var recompensa_experiencia := 20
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
var _anim: AnimationPlayer
var _visual: Node3D

static var _tintas := {}

func configurar(nova_equipe: String, novo_caminho: Array) -> void:
	equipe = nova_equipe
	caminho = novo_caminho
	proximo = 0
	add_to_group("minions")
	add_to_group("time_" + equipe)
	if equipe == "vermelha":
		add_to_group("inimigos")
	var cor := Color(0.25, 0.45, 1.0) if equipe == "azul" else Color(0.9, 0.25, 0.25)
	Pecas.toro(self, 0.38, 0.5, cor, Vector3(0.0, 0.06, 0.0))
	var modelo := Modelos.criar(self, "res://assets/minions/Skeleton_Minion.glb", 0.65, Vector3.ZERO, PI)
	_tingir(modelo, cor)
	_visual = modelo
	_anim = Modelos.animador(modelo)
	_barra = Pecas.caixa(self, Vector3(0.9, 0.1, 0.1), cor, Vector3(0.0, 1.75, 0.0), Vector3.ZERO, true)

## Mistura a cor do time no material (sem segunda passada de desenho, ao contrário de um véu).
func _tingir(modelo: Node3D, cor: Color) -> void:
	for malha in modelo.find_children("*", "MeshInstance3D", true, false):
		for i in malha.mesh.get_surface_count():
			var original: Material = malha.mesh.surface_get_material(i)
			if not original is BaseMaterial3D:
				continue
			var chave := "%d_%s" % [original.get_instance_id(), equipe]
			if not _tintas.has(chave):
				var m: BaseMaterial3D = original.duplicate()
				m.albedo_color = Color.WHITE.lerp(cor, 0.45)
				_tintas[chave] = m
			malha.set_surface_override_material(i, _tintas[chave])

func receber_dano(valor: int, tipo: String = "fisico") -> void:
	if not vivo:
		return
	var defesa := defesa_magica if tipo == "magico" else defesa_fisica
	vida = Combate.aplicar_dano(vida, Combate.dano_com_defesa(valor, defesa))
	_barra.scale.x = maxf(0.01, float(vida) / float(vida_max))
	if vida <= 0:
		vivo = false
		# O corpo vai para a cena principal: os filhos de Ondas são só minions.
		if get_parent() != null:
			Efeitos.cadaver(get_parent().get_parent(), _visual)
		visible = false
		queue_free()

## Inimigo vivo mais próximo dentro da percepção (ou null).
func escolher_inimigo(candidatos: Array):
	var melhor = null
	var menor: float = PERCEPCAO
	var prioridade_melhor := 99
	for c in candidatos:
		if not c.vivo:
			continue
		var d: float = Combate.distancia_plana(position, c.position) - float(c.raio)
		var prioridade := 1
		if "eh_minion" in c and c.eh_minion:
			prioridade = 0
		elif "tipo" in c and c.tipo == "torre":
			prioridade = 2
		elif "tipo" in c and c.tipo == "nexo":
			prioridade = 3
		if d <= PERCEPCAO and (prioridade < prioridade_melhor or (prioridade == prioridade_melhor and d < menor)):
			menor = d
			prioridade_melhor = prioridade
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
			Modelos.repetir(_anim, "Idle")
			if recarga <= 0.0:
				Modelos.uma_vez(_anim, "1H_Melee_Attack_Chop", 1.3)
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
	Modelos.repetir(_anim, "Walking_A")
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
