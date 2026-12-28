extends RefCounted
# Cinemática inversa de dois ossos: leva a mão até um ponto do mundo.

static func girar(sk: Skeleton3D, osso: int, de: Vector3, para: Vector3):
	if de.length() < 0.001 or para.length() < 0.001:
		return
	var q = Quaternion(de.normalized(), para.normalized())
	definir(sk, osso, Basis(q) * sk.get_bone_global_pose(osso).basis)

static func definir(sk: Skeleton3D, osso: int, base_global: Basis):
	var pai = sk.get_bone_parent(osso)
	var bp = sk.get_bone_global_pose(pai).basis if pai >= 0 else Basis.IDENTITY
	sk.set_bone_pose_rotation(osso, (bp.inverse() * base_global).orthonormalized().get_rotation_quaternion())

static func alcancar(sk: Skeleton3D, ids: Array, alvo_mundo: Vector3, polo_mundo: Vector3):
	var inv = sk.global_transform.affine_inverse()
	var alvo = inv * alvo_mundo
	var raiz = sk.get_bone_global_pose(ids[0]).origin
	var a = raiz.distance_to(sk.get_bone_global_pose(ids[1]).origin)
	var b = sk.get_bone_global_pose(ids[1]).origin.distance_to(sk.get_bone_global_pose(ids[2]).origin)
	var reta = alvo - raiz
	var d = clamp(reta.length(), abs(a - b) + 0.001, a + b - 0.001)
	var dir = reta.normalized()
	var polo = inv.basis * polo_mundo
	var lado = (polo - dir * polo.dot(dir)).normalized()
	var c = clamp((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
	var cotovelo = raiz + dir * a * c + lado * a * sqrt(1.0 - c * c)
	girar(sk, ids[0], sk.get_bone_global_pose(ids[1]).origin - raiz, cotovelo - raiz)
	var cot = sk.get_bone_global_pose(ids[1]).origin
	girar(sk, ids[1], sk.get_bone_global_pose(ids[2]).origin - cot, raiz + dir * d - cot)

# orienta a mão: "frente" é a direção dos dedos, "cruz" vai do indicador ao mindinho
static func mao(sk: Skeleton3D, punho: int, meio: int, ind: int, minimo: int, frente: Vector3, cruz: Vector3):
	var r0 = sk.get_bone_global_rest(punho)
	var f0 = (sk.get_bone_global_rest(meio).origin - r0.origin).normalized()
	var c0 = sk.get_bone_global_rest(minimo).origin - sk.get_bone_global_rest(ind).origin
	var inv = sk.global_transform.basis.orthonormalized().inverse()
	var B0 = quadro(f0, c0)
	var B1 = quadro(inv * frente, inv * cruz)
	definir(sk, punho, B1 * B0.inverse() * r0.basis)

static func quadro(f: Vector3, c: Vector3) -> Basis:
	f = f.normalized()
	c = (c - f * c.dot(f)).normalized()
	return Basis(f, c, f.cross(c))

# fecha os dedos em direção à palma
static func fechar(sk: Skeleton3D, cadeia: Array, punho: int, ind: int, minimo: int, meio: int, angulo: float, sinal: float):
	var p = sk.get_bone_global_pose(punho).origin
	var f = (sk.get_bone_global_pose(meio).origin - p).normalized()
	var c = (sk.get_bone_global_pose(minimo).origin - sk.get_bone_global_pose(ind).origin).normalized()
	var eixo = c * sinal
	for osso in cadeia:
		var g = sk.get_bone_global_pose(osso).basis
		definir(sk, osso, Basis(eixo, angulo) * g)
