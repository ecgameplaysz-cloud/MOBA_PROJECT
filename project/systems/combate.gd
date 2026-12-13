extends RefCounted

## Regras de combate puras, sem dependência de cena (fáceis de testar).

## Vida depois de receber dano. Nunca fica abaixo de zero; dano negativo é ignorado.
static func aplicar_dano(vida: int, dano: int) -> int:
	return maxi(0, vida - maxi(0, dano))

## Reduz dano por defesa; defesa zero mantém o dano original.
static func dano_com_defesa(dano: int, defesa: float) -> int:
	if dano <= 0:
		return 0
	return maxi(1, roundi(float(dano) * 100.0 / (100.0 + maxf(0.0, defesa))))

## Distância no chão (ignora a altura).
static func distancia_plana(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## Verdadeiro se b está ao alcance de a (no chão).
static func em_alcance(a: Vector3, b: Vector3, alcance: float) -> bool:
	return distancia_plana(a, b) <= alcance
