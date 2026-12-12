extends RefCounted

const Pecas = preload("res://systems/pecas.gd")

## Monta o modelo 3D de um herói com formas básicas. Pés em y = 0, frente em -Z.
static func construir(raiz: Node3D, id: String, cor: Color) -> void:
	var pele := Color(0.95, 0.78, 0.62)
	var escuro := Color(0.18, 0.18, 0.22)
	var metal := Color(0.75, 0.78, 0.82)
	var madeira := Color(0.4, 0.27, 0.15)

	# Pernas (todos os heróis)
	Pecas.caixa(raiz, Vector3(0.25, 0.8, 0.3), escuro, Vector3(-0.18, 0.4, 0.0))
	Pecas.caixa(raiz, Vector3(0.25, 0.8, 0.3), escuro, Vector3(0.18, 0.4, 0.0))

	match id:
		"guerreiro":
			Pecas.caixa(raiz, Vector3(0.85, 0.8, 0.5), cor, Vector3(0.0, 1.2, 0.0))
			Pecas.caixa(raiz, Vector3(0.22, 0.7, 0.25), cor.darkened(0.2), Vector3(-0.55, 1.2, 0.0))
			Pecas.caixa(raiz, Vector3(0.22, 0.7, 0.25), cor.darkened(0.2), Vector3(0.55, 1.2, 0.0))
			Pecas.esfera(raiz, 0.28, pele, Vector3(0.0, 1.85, 0.0))
			Pecas.esfera(raiz, 0.33, metal, Vector3(0.0, 1.92, 0.0))
			Pecas.caixa(raiz, Vector3(0.08, 0.3, 0.5), Color(0.85, 0.15, 0.15), Vector3(0.0, 2.3, 0.0))
			Pecas.caixa(raiz, Vector3(0.12, 0.9, 0.7), metal, Vector3(-0.78, 1.2, -0.1))
			Pecas.caixa(raiz, Vector3(0.08, 0.08, 1.1), metal, Vector3(0.7, 1.2, -0.55))
			Pecas.caixa(raiz, Vector3(0.5, 0.08, 0.08), madeira, Vector3(0.7, 1.2, -0.05))
		"arqueiro":
			Pecas.caixa(raiz, Vector3(0.6, 0.8, 0.4), cor, Vector3(0.0, 1.2, 0.0))
			Pecas.caixa(raiz, Vector3(0.18, 0.7, 0.2), cor.darkened(0.2), Vector3(-0.42, 1.2, 0.0))
			Pecas.caixa(raiz, Vector3(0.18, 0.7, 0.2), cor.darkened(0.2), Vector3(0.42, 1.2, 0.0))
			Pecas.esfera(raiz, 0.26, pele, Vector3(0.0, 1.82, 0.0))
			Pecas.cilindro(raiz, 0.0, 0.4, 0.6, cor.darkened(0.4), Vector3(0.0, 2.15, 0.0))
			Pecas.toro(raiz, 0.55, 0.6, madeira, Vector3(-0.7, 1.3, -0.15), Vector3(0.0, 0.0, 90.0))
			Pecas.cilindro(raiz, 0.12, 0.12, 0.7, madeira, Vector3(0.2, 1.4, 0.3), Vector3(20.0, 0.0, 0.0))
		"mago":
			Pecas.cilindro(raiz, 0.3, 0.6, 1.4, cor, Vector3(0.0, 0.8, 0.0))
			Pecas.caixa(raiz, Vector3(0.2, 0.6, 0.22), cor.darkened(0.2), Vector3(-0.42, 1.25, 0.0))
			Pecas.caixa(raiz, Vector3(0.2, 0.6, 0.22), cor.darkened(0.2), Vector3(0.42, 1.25, 0.0))
			Pecas.esfera(raiz, 0.26, pele, Vector3(0.0, 1.85, 0.0))
			Pecas.cilindro(raiz, 0.55, 0.55, 0.05, cor.darkened(0.3), Vector3(0.0, 2.05, 0.0))
			Pecas.cilindro(raiz, 0.0, 0.4, 0.8, cor.darkened(0.3), Vector3(0.0, 2.45, 0.0))
			Pecas.cilindro(raiz, 0.05, 0.05, 2.0, madeira, Vector3(0.7, 1.0, -0.3))
			Pecas.esfera(raiz, 0.18, Color(0.3, 0.9, 1.0), Vector3(0.7, 2.1, -0.3), true)
		_:
			Pecas.caixa(raiz, Vector3(0.6, 0.8, 0.4), cor, Vector3(0.0, 1.2, 0.0))
			Pecas.esfera(raiz, 0.26, pele, Vector3(0.0, 1.82, 0.0))
