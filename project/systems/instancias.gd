extends RefCounted

## Desenha muitas cópias de um mesmo modelo parado com MultiMesh (poucas chamadas de desenho).
## Uso: adicionar() várias vezes e depois montar() uma vez.

var _grupos := {}
static var _partes := {}
static var _tingidos := {}

## Malhas de um modelo, cada uma com sua posição dentro dele.
static func partes(caminho: String) -> Array:
	if not _partes.has(caminho):
		var cena: Node = load(caminho).instantiate()
		var lista := []
		_coletar(cena, Transform3D.IDENTITY, lista)
		cena.free()
		_partes[caminho] = lista
	return _partes[caminho]

static func _coletar(no: Node, base: Transform3D, lista: Array) -> void:
	var t := base
	if no is Node3D:
		t = base * (no as Node3D).transform
	if no is MeshInstance3D:
		lista.append([(no as MeshInstance3D).mesh, t])
	for filho in no.get_children():
		_coletar(filho, t, lista)

## Cópia da malha com a cor do material multiplicada por `tom`.
static func tingir(malha: Mesh, tom: Color) -> Mesh:
	if tom == Color.WHITE:
		return malha
	var chave := "%d_%s" % [malha.get_instance_id(), tom.to_html()]
	if not _tingidos.has(chave):
		var copia: Mesh = malha.duplicate()
		for i in copia.get_surface_count():
			var m: Material = copia.surface_get_material(i)
			if m is BaseMaterial3D:
				var novo: BaseMaterial3D = m.duplicate()
				novo.albedo_color *= tom
				copia.surface_set_material(i, novo)
		_tingidos[chave] = copia
	return _tingidos[chave]

func adicionar(caminho: String, escala: float, pos: Vector3, giro_y: float = 0.0, tom: Color = Color.WHITE, sombra: bool = true) -> void:
	var t := Transform3D(Basis(Vector3.UP, giro_y).scaled(Vector3.ONE * escala), pos)
	# Fatias ao longo do mapa: o que está fora da câmera deixa de ser desenhado.
	var fatia := int(floor(pos.z / 18.0))
	for parte in partes(caminho):
		var malha: Mesh = tingir(parte[0], tom)
		_por(malha, fatia, sombra, t * (parte[1] as Transform3D))

## Para malhas criadas por código (grama, flores).
func adicionar_malha(malha: Mesh, t: Transform3D, sombra: bool = false) -> void:
	_por(malha, int(floor(t.origin.z / 18.0)), sombra, t)

func _por(malha: Mesh, fatia: int, sombra: bool, t: Transform3D) -> void:
	var chave := "%d_%d_%s" % [malha.get_instance_id(), fatia, str(sombra)]
	if not _grupos.has(chave):
		_grupos[chave] = {"malha": malha, "sombra": sombra, "lista": []}
	_grupos[chave]["lista"].append(t)

func montar(pai: Node3D) -> int:
	var total := 0
	for g in _grupos.values():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = g["malha"]
		mm.instance_count = g["lista"].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, g["lista"][i])
		total += mm.instance_count
		var no := MultiMeshInstance3D.new()
		no.multimesh = mm
		if not g["sombra"]:
			no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(no)
	_grupos.clear()
	return total
