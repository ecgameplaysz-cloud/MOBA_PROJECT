extends RefCounted

## Carrega os modelos 3D prontos (CC0, ver assets/CREDITOS.md) e cuida das animações.

## Cria uma cópia do modelo dentro de `pai`, com a escala dada.
static func criar(pai: Node3D, caminho: String, escala: float, pos: Vector3 = Vector3.ZERO, giro_y: float = 0.0) -> Node3D:
	var no: Node3D = load(caminho).instantiate()
	no.scale = Vector3.ONE * escala
	no.position = pos
	no.rotation.y = giro_y
	pai.add_child(no)
	return no

## Esconde as malhas cujo nome está na lista (os personagens vêm com várias armas juntas).
static func esconder(no: Node, nomes: Array) -> void:
	for m in no.find_children("*", "MeshInstance3D", true, false):
		if String(m.name) in nomes:
			m.visible = false

static func animador(no: Node) -> AnimationPlayer:
	var lista := no.find_children("*", "AnimationPlayer", true, false)
	return lista[0] if not lista.is_empty() else null

## Toca uma animação em repetição, sem reiniciar se já for a atual.
static func repetir(anim: AnimationPlayer, nome: String) -> void:
	if anim == null or not anim.is_inside_tree() or not anim.has_animation(nome):
		return
	# Deixa um golpe terminar antes de voltar para "parado".
	if nome == "Idle" and anim.is_playing() and anim.get_animation(anim.current_animation).loop_mode == Animation.LOOP_NONE:
		return
	anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	if anim.current_animation != nome:
		anim.play(nome, 0.15)

## Toca uma animação uma vez, desde o começo (ataques).
static func uma_vez(anim: AnimationPlayer, nome: String, velocidade: float = 1.0) -> void:
	if anim == null or not anim.is_inside_tree() or not anim.has_animation(nome):
		return
	anim.stop()
	anim.play(nome, 0.1, velocidade)
