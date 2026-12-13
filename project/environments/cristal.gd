extends MeshInstance3D

## Cristal de energia (modelo original, gerado por código) que flutua sobre o nexo.

var _base := 0.0
var _t := 0.0

func configurar(cor: Color) -> void:
	var malha := SphereMesh.new()
	# Poucos segmentos = formato facetado de cristal.
	malha.radial_segments = 4
	malha.rings = 1
	malha.radius = 0.55
	malha.height = 1.8
	mesh = malha
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.emission_enabled = true
	m.emission = cor
	m.emission_energy_multiplier = 0.8
	m.roughness = 0.2
	material_override = m

func _ready() -> void:
	_base = position.y

func _process(delta: float) -> void:
	_t += delta
	rotation.y += delta
	position.y = _base + sin(_t * 2.0) * 0.2
