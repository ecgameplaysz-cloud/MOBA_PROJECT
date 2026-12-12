extends RefCounted

## Ajudantes para montar modelos 3D simples (low-poly) só com formas básicas.

static var _cache := {}

static func material(cor: Color, brilho: bool = false) -> StandardMaterial3D:
	var chave: String = "%s_%s" % [cor.to_html(), str(brilho)]
	if not _cache.has(chave):
		var m := StandardMaterial3D.new()
		m.albedo_color = cor
		if brilho:
			m.emission_enabled = true
			m.emission = cor
		_cache[chave] = m
	return _cache[chave]

static func _adicionar(pai: Node3D, malha: Mesh, cor: Color, pos: Vector3, rot: Vector3, brilho: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = material(cor, brilho)
	mi.position = pos
	mi.rotation_degrees = rot
	pai.add_child(mi)
	return mi

static func caixa(pai: Node3D, tamanho: Vector3, cor: Color, pos: Vector3, rot: Vector3 = Vector3.ZERO, brilho: bool = false) -> MeshInstance3D:
	var malha := BoxMesh.new()
	malha.size = tamanho
	return _adicionar(pai, malha, cor, pos, rot, brilho)

## Cilindro, tronco de cone ou cone (raio_topo = 0).
static func cilindro(pai: Node3D, raio_topo: float, raio_base: float, altura: float, cor: Color, pos: Vector3, rot: Vector3 = Vector3.ZERO, brilho: bool = false) -> MeshInstance3D:
	var malha := CylinderMesh.new()
	malha.top_radius = raio_topo
	malha.bottom_radius = raio_base
	malha.height = altura
	malha.radial_segments = 12
	return _adicionar(pai, malha, cor, pos, rot, brilho)

static func esfera(pai: Node3D, raio: float, cor: Color, pos: Vector3, brilho: bool = false) -> MeshInstance3D:
	var malha := SphereMesh.new()
	malha.radius = raio
	malha.height = raio * 2.0
	malha.radial_segments = 12
	malha.rings = 6
	return _adicionar(pai, malha, cor, pos, Vector3.ZERO, brilho)

static func toro(pai: Node3D, raio_interno: float, raio_externo: float, cor: Color, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var malha := TorusMesh.new()
	malha.inner_radius = raio_interno
	malha.outer_radius = raio_externo
	return _adicionar(pai, malha, cor, pos, rot, false)
