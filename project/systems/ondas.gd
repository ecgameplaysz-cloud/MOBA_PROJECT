extends Node3D

## Cria as ondas de minions: a cada INTERVALO, uma onda por lane para cada time.

const Minion = preload("res://characters/minion.gd")

const INTERVALO := 30.0
const PRIMEIRA_ONDA := 3.0
const POR_ONDA := 3
## Limite de minions vivos por time, para não pesar no celular.
const MAXIMO_POR_TIME := 18
const LANES_X := [-72.0, 0.0, 72.0]
const DESVIO := 1.8
const CONEXOES_SECUNDARIAS := [
	[Vector2(-72.0, 55.0), Vector2(-48.0, 58.0), Vector2(-32.0, 53.0), Vector2(-14.0, 44.0)],
	[Vector2(-3.0, -50.0), Vector2(20.0, -54.0), Vector2(45.0, -51.0), Vector2(72.0, -55.0)],
]

var ativo := false
var tempo := 0.0

func iniciar() -> void:
	ativo = true
	tempo = INTERVALO - PRIMEIRA_ONDA

func parar() -> void:
	ativo = false

## Traçados do time azul; o vermelho percorre a mesma rota no sentido oposto.
static func pontos_rota(lane_x: float) -> Array:
	match int(lane_x):
		-72:
			return [
				Vector3(-10.0, 0.0, 99.0),
				Vector3(-54.0, 0.0, 76.0),
				Vector3(-72.0, 0.0, 38.0),
				Vector3(-72.0, 0.0, -38.0),
				Vector3(-54.0, 0.0, -76.0),
				Vector3(10.0, 0.0, -99.0)
			]
		0:
			return [
				Vector3(-8.0, 0.0, 99.0),
				Vector3(-24.0, 0.0, 66.0),
				Vector3(-8.0, 0.0, 32.0),
				Vector3(28.0, 0.0, 0.0),
				Vector3(12.0, 0.0, -34.0),
				Vector3(-20.0, 0.0, -68.0),
				Vector3(8.0, 0.0, -99.0)
			]
		72:
			return [
				Vector3(10.0, 0.0, 99.0),
				Vector3(54.0, 0.0, 76.0),
				Vector3(72.0, 0.0, 38.0),
				Vector3(72.0, 0.0, -38.0),
				Vector3(54.0, 0.0, -76.0),
				Vector3(-10.0, 0.0, -99.0)
			]
	return []

## Caminho de um time por uma lane, com uma faixa lateral livre das torres.
static func caminho(equipe: String, lane_x: float) -> Array:
	var rota: Array = pontos_rota(lane_x)
	if equipe == "vermelha":
		rota.reverse()
	return _desviar_rota(rota, DESVIO if equipe == "azul" else -DESVIO)

static func _desviar_rota(rota: Array, distancia: float) -> Array:
	var resultado: Array = []
	for i in rota.size():
		var anterior: Vector3 = rota[maxi(0, i - 1)]
		var proximo: Vector3 = rota[mini(rota.size() - 1, i + 1)]
		var direcao := Vector2(proximo.x - anterior.x, proximo.z - anterior.z).normalized()
		var normal := Vector3(direcao.y, 0.0, -direcao.x)
		resultado.append(rota[i] + normal * distancia)
	return resultado

static func ponto_rota_em_z(lane_x: float, z: float) -> Vector3:
	var rota := pontos_rota(lane_x)
	for i in range(rota.size() - 1):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[i + 1]
		if is_equal_approx(a.z, b.z):
			if is_equal_approx(z, a.z):
				return Vector3((a.x + b.x) * 0.5, 0.0, z)
			continue
		if z >= minf(a.z, b.z) and z <= maxf(a.z, b.z):
			var t := (z - a.z) / (b.z - a.z)
			return a.lerp(b, t)
	return Vector3.ZERO

static func direcao_rota_em_z(lane_x: float, z: float) -> Vector3:
	var rota := pontos_rota(lane_x)
	for i in range(rota.size() - 1):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[i + 1]
		if z >= minf(a.z, b.z) and z <= maxf(a.z, b.z):
			return (b - a).normalized()
	return Vector3.FORWARD

static func distancia_a_rota(ponto: Vector2) -> float:
	var menor := INF
	for lane in LANES_X:
		var rota: Array = []
		for ponto_rota in pontos_rota(lane):
			rota.append(Vector2(ponto_rota.x, ponto_rota.z))
		menor = minf(menor, _distancia_tracado(ponto, rota))
	return menor

static func distancia_a_conexao(ponto: Vector2) -> float:
	var menor := INF
	for rota in CONEXOES_SECUNDARIAS:
		menor = minf(menor, _distancia_tracado(ponto, rota))
	return menor

static func comprimento_rota(lane_x: float) -> float:
	var rota := pontos_rota(lane_x)
	var total := 0.0
	for i in range(rota.size() - 1):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[i + 1]
		total += a.distance_to(b)
	return total

static func ponto_rota_distancia(lane_x: float, distancia: float) -> Vector3:
	var rota := pontos_rota(lane_x)
	var restante := clampf(distancia, 0.0, comprimento_rota(lane_x))
	for i in range(rota.size() - 1):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[i + 1]
		var trecho := a.distance_to(b)
		if restante <= trecho:
			return a.lerp(b, restante / trecho)
		restante -= trecho
	return rota[rota.size() - 1]

static func distancia_rota_ate_ponto(lane_x: float, ponto: Vector3) -> float:
	var rota := pontos_rota(lane_x)
	var acumulada := 0.0
	var melhor_distancia := INF
	var melhor_progresso := 0.0
	for i in range(rota.size() - 1):
		var a: Vector3 = rota[i]
		var b: Vector3 = rota[i + 1]
		var inicio := Vector2(a.x, a.z)
		var segmento := Vector2(b.x - a.x, b.z - a.z)
		var fracao := clampf((Vector2(ponto.x, ponto.z) - inicio).dot(segmento) / segmento.length_squared(), 0.0, 1.0)
		var projetado := inicio + segmento * fracao
		var distancia := Vector2(ponto.x, ponto.z).distance_to(projetado)
		if distancia < melhor_distancia:
			melhor_distancia = distancia
			melhor_progresso = acumulada + segmento.length() * fracao
		acumulada += segmento.length()
	return melhor_progresso

static func _distancia_tracado(ponto: Vector2, rota: Array) -> float:
	var menor := INF
	for i in range(rota.size() - 1):
		var inicio: Vector2 = rota[i]
		var segmento: Vector2 = rota[i + 1] - inicio
		var t := clampf((ponto - inicio).dot(segmento) / segmento.length_squared(), 0.0, 1.0)
		menor = minf(menor, ponto.distance_to(inicio + segmento * t))
	return menor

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
