extends RefCounted

## Funções puras de movimento, sem dependência de cena (fáceis de testar).

## Limites do mapa (metade da largura e do comprimento do chão, menos uma folga).
const LIMITE_X := 118.0
const LIMITE_Z := 118.0

## Dá um passo em direção ao alvo sem ultrapassá-lo.
static func proximo_passo(posicao: Vector3, alvo: Vector3, velocidade: float, delta: float) -> Vector3:
	return posicao.move_toward(alvo, velocidade * delta)

## Mantém o ponto dentro do mapa.
static func limitar_ao_mapa(ponto: Vector3) -> Vector3:
	return Vector3(clampf(ponto.x, -LIMITE_X, LIMITE_X), ponto.y, clampf(ponto.z, -LIMITE_Z, LIMITE_Z))

## Onde o raio da câmera encontra o chão (plano y = 0). Retorna null se não encontrar.
static func ponto_no_chao(origem: Vector3, direcao: Vector3) -> Variant:
	return Plane(Vector3.UP, 0.0).intersects_ray(origem, direcao)
