extends RefCounted

## Efeitos mágicos originais (só recursos nativos do Godot). São apenas visuais:
## o dano continua imediato, como antes.

const FLECHA: PackedScene = preload("res://assets/efeitos/arrow.gltf")
## Limite de efeitos vivos ao mesmo tempo, para não pesar no celular.
const MAXIMO := 24

static var ativos := 0
static var _materiais := {}

static func _material(cor: Color) -> StandardMaterial3D:
	var chave := cor.to_html()
	if not _materiais.has(chave):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = cor
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_materiais[chave] = m
	return _materiais[chave]

static func _pode(pai: Node) -> bool:
	return pai != null and pai.is_inside_tree() and ativos < MAXIMO

static func _registrar(no: Node) -> void:
	ativos += 1
	no.tree_exited.connect(func(): ativos -= 1)

static func _particulas(cor: Color, quantidade: int, tamanho: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var cubo := BoxMesh.new()
	cubo.size = Vector3.ONE * tamanho
	cubo.material = _material(cor)
	p.mesh = cubo
	p.amount = quantidade
	p.gravity = Vector3.ZERO
	var curva := Curve.new()
	curva.add_point(Vector2(0.0, 1.0))
	curva.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curva
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

## Estouro curto de faíscas (impactos, mortes, explosões).
static func estouro(pai: Node, pos: Vector3, cor: Color, forca: float = 1.0) -> void:
	if not _pode(pai):
		return
	var p := _particulas(cor, int(14 * minf(forca, 3.0)), 0.16 * forca)
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.45
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 2.0 * forca
	p.initial_velocity_max = 4.0 * forca
	p.gravity = Vector3(0.0, -6.0, 0.0)
	p.position = pos
	_registrar(p)
	pai.add_child(p)
	p.emitting = true
	pai.get_tree().create_timer(0.8).timeout.connect(p.queue_free)

## Projétil que voa de `de` até `ate` e estoura na chegada.
## tipo: "flecha", "fogo" ou "energia".
static func projetil(pai: Node, de: Vector3, ate: Vector3, tipo: String, cor: Color) -> void:
	if not _pode(pai):
		return
	var raiz := Node3D.new()
	raiz.position = de
	if tipo == "flecha":
		var flecha: Node3D = FLECHA.instantiate()
		flecha.scale = Vector3.ONE * 1.4
		raiz.add_child(flecha)
		# A flecha do pacote aponta para +Y.
		flecha.rotation.x = -PI / 2.0
	else:
		var bola := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = 0.24 if tipo == "fogo" else 0.18
		esfera.height = esfera.radius * 2.0
		esfera.radial_segments = 8
		esfera.rings = 4
		esfera.material = _material(cor)
		bola.mesh = esfera
		bola.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(bola)
		var rastro := _particulas(cor, 16, 0.18)
		rastro.local_coords = false
		rastro.lifetime = 0.25
		rastro.initial_velocity_max = 0.5
		rastro.spread = 180.0
		raiz.add_child(rastro)
	_registrar(raiz)
	pai.add_child(raiz)
	if not de.is_equal_approx(ate) and absf((ate - de).normalized().y) < 0.99:
		raiz.look_at_from_position(de, ate)
	var voo := raiz.create_tween()
	voo.tween_property(raiz, "position", ate, clampf(de.distance_to(ate) / 24.0, 0.08, 0.4))
	voo.tween_callback(func():
		raiz.queue_free()
		estouro(pai, ate, cor, 0.8))

## Deixa uma cópia do modelo tocando a animação de morte e some depois.
## Não interfere nas regras: quem morreu já saiu do jogo.
static func cadaver(pai: Node, modelo: Node3D, duracao: float = 1.4) -> void:
	if modelo == null or not _pode(pai) or not modelo.is_inside_tree():
		return
	var onde := modelo.global_transform
	var copia: Node3D = modelo.duplicate()
	_registrar(copia)
	pai.add_child(copia)
	copia.global_transform = onde
	copia.visible = true
	var lista := copia.find_children("*", "AnimationPlayer", true, false)
	if not lista.is_empty() and lista[0].has_animation("Death_A"):
		lista[0].get_animation("Death_A").loop_mode = Animation.LOOP_NONE
		lista[0].play("Death_A")
	pai.get_tree().create_timer(duracao).timeout.connect(copia.queue_free)
