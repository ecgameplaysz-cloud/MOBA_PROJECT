extends Node3D

## Cria as ondas de minions: a cada INTERVALO, uma onda por lane para cada time.

const Minion = preload("res://characters/minion.gd")

const INTERVALO := 30.0
const PRIMEIRA_ONDA := 3.0
const POR_ONDA := 3
## Limite de minions vivos por time, para não pesar no celular.
const MAXIMO_POR_TIME := 18
const INTERVALO_IA := 0.1
const LANES_X := [-12.0, 0.0, 12.0]
## Os minions andam na beirada da lane, para não atravessar as torres (que ficam no meio).
const DESVIO := 1.6

var ativo := false
var tempo := 0.0
var _tempo_ia := 0.0

func iniciar() -> void:
	ativo = true
	tempo = INTERVALO - PRIMEIRA_ONDA
	_tempo_ia = 0.0

func parar() -> void:
	ativo = false

## Caminho de um time por uma lane: sai da base, desce a lane e termina no nexo inimigo.
static func caminho(equipe: String, lane_x: float) -> Array:
	var sentido := -1.0 if equipe == "azul" else 1.0
	var x := lane_x + DESVIO
	return [
		Vector3(x, 0.0, -sentido * 25.0),
		Vector3(x, 0.0, sentido * 26.0),
		Vector3(0.0, 0.0, sentido * 32.0),
	]

func vivos(equipe: String) -> int:
	var n := 0
	for m in get_children():
		if m.vivo and m.equipe == equipe:
			n += 1
	return n

func criar_onda() -> void:
	for equipe in ["azul", "vermelha"]:
		var total := vivos(equipe)
		# Um por lane de cada vez: se o limite cortar a onda, as lanes continuam equilibradas.
		for i in POR_ONDA:
			if total + LANES_X.size() > MAXIMO_POR_TIME:
				break
			for lane_x in LANES_X:
				_criar_minion(equipe, lane_x, i)
				total += 1

func _criar_minion(equipe: String, lane_x: float, posicao_na_fila: int) -> void:
	var m = Minion.new()
	var rota := caminho(equipe, lane_x)
	m.configurar(equipe, rota)
	var recuo := float(posicao_na_fila) * 1.3 * (1.0 if equipe == "azul" else -1.0)
	m.position = rota[0] + Vector3(0.0, 0.0, recuo)
	add_child(m)

func _physics_process(delta: float) -> void:
	if not ativo:
		return
	tempo += delta
	if tempo >= INTERVALO:
		tempo -= INTERVALO
		criar_onda()
	_tempo_ia += delta
	if _tempo_ia < INTERVALO_IA:
		return
	var delta_ia := _tempo_ia
	_tempo_ia = 0.0
	var por_time := {"azul": [], "vermelha": []}
	for minion in get_children():
		if minion.vivo:
			por_time[minion.equipe].append(minion)
	for minion in por_time["azul"]:
		minion.agir(por_time["vermelha"], por_time["azul"], delta_ia)
	for minion in por_time["vermelha"]:
		minion.agir(por_time["azul"], por_time["vermelha"], delta_ia)
