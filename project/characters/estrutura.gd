extends Node3D

## Torre ou nexo (base). Torres atacam quem for do outro time, primeiro os minions.
## Estruturas vermelhas são inimigos do jogador; as azuis são aliadas.

signal destruida(estrutura)

const Combate = preload("res://systems/combate.gd")
const Pecas = preload("res://systems/pecas.gd")
const Modelos = preload("res://systems/modelos.gd")
const Efeitos = preload("res://systems/efeitos.gd")
const Cristal = preload("res://environments/cristal.gd")

var tipo := "torre"
var equipe := "vermelha"
var vida_max: int = 400
var vida: int = 400
var vivo := true

## Tamanho, usado pelo herói para calcular alcance e toque.
var raio := 1.2
var altura := 4.0

## Ataque (nexo não ataca: dano 0).
var alcance := 8.0
var dano: int = 25
var intervalo := 1.4
var recarga := 0.0

func _ready() -> void:
	add_to_group("time_" + equipe)
	if equipe == "vermelha":
		add_to_group("inimigos")

## Define o tipo ("torre" ou "nexo") e a equipe ("azul" ou "vermelha"), e monta o modelo.
func configurar(novo_tipo: String, nova_equipe: String) -> void:
	tipo = novo_tipo
	equipe = nova_equipe
	if tipo == "nexo":
		vida_max = 800
		raio = 4.0
		altura = 8.5
		alcance = 0.0
		dano = 0
	else:
		vida_max = 400
		raio = 1.6
		altura = 5.5
		alcance = 8.0
		dano = 25
	vida = vida_max
	vivo = true
	_construir_modelo()
	_atualizar_rotulo()

func _construir_modelo() -> void:
	for filho in get_children():
		remove_child(filho)
		filho.free()
	var corpo := StaticBody3D.new()
	corpo.name = "Colisao"
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	forma.name = "Forma"
	var cilindro := CylinderShape3D.new()
	cilindro.radius = raio if tipo == "torre" else raio * 1.25
	cilindro.height = altura + 1.0
	forma.shape = cilindro
	forma.position.y = cilindro.height * 0.5
	corpo.add_child(forma)
	add_child(corpo)
	var sufixo := "blue" if equipe == "azul" else "red"
	if tipo == "nexo":
		Modelos.criar(self, "res://assets/cenario/building_castle_%s.gltf" % sufixo, 2.6)
		var cristal := Cristal.new()
		cristal.configurar(_cor_energia())
		cristal.position.y = altura + 0.2
		add_child(cristal)
	else:
		Modelos.criar(self, "res://assets/cenario/building_tower_A_%s.gltf" % sufixo, 2.4)
	var rotulo := Label3D.new()
	rotulo.name = "Rotulo"
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.no_depth_test = true
	rotulo.pixel_size = 0.005
	rotulo.font_size = 64
	rotulo.outline_size = 16
	rotulo.position = Vector3(0.0, altura + 1.6, 0.0)
	add_child(rotulo)

func receber_dano(valor: int) -> void:
	if not vivo:
		return
	vida = Combate.aplicar_dano(vida, valor)
	_atualizar_rotulo()
	if vida <= 0:
		vivo = false
		visible = false
		var grande := 2.5 if tipo == "nexo" else 1.6
		Efeitos.estouro(get_parent(), position + Vector3(0.0, 2.0, 0.0), Color(1.0, 0.55, 0.15), grande)
		destruida.emit(self)

## Ataca um inimigo ao alcance, respeitando o intervalo entre ataques.
## Minions têm prioridade; entre iguais, o mais próximo.
func atacar_inimigos(candidatos: Array, delta: float) -> void:
	recarga = maxf(0.0, recarga - delta)
	if not vivo or dano <= 0 or recarga > 0.0:
		return
	var melhor = null
	var menor := INF
	var melhor_minion := false
	for c in candidatos:
		if not c.vivo:
			continue
		var d: float = Combate.distancia_plana(position, c.position)
		if d > alcance:
			continue
		var minion: bool = "eh_minion" in c
		if (minion and not melhor_minion) or (minion == melhor_minion and d < menor):
			melhor = c
			menor = d
			melhor_minion = minion
	if melhor != null:
		Efeitos.projetil(get_parent(), position + Vector3(0.0, altura * 0.85, 0.0), melhor.position + Vector3(0.0, 0.8, 0.0), "energia", _cor_energia())
		melhor.receber_dano(dano)
		recarga = intervalo

func _process(delta: float) -> void:
	var rival := "vermelha" if equipe == "azul" else "azul"
	atacar_inimigos(get_tree().get_nodes_in_group("time_" + rival), delta)

func _cor_energia() -> Color:
	return Color(0.3, 0.7, 1.0) if equipe == "azul" else Color(1.0, 0.3, 0.25)

func _atualizar_rotulo() -> void:
	var rotulo = get_node_or_null("Rotulo")
	if rotulo != null:
		rotulo.text = "%s %d/%d" % [tipo.capitalize(), vida, vida_max]
