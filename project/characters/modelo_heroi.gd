extends RefCounted

const Pecas = preload("res://systems/pecas.gd")
const Modelos = preload("res://systems/modelos.gd")

## Modelo, armas escondidas e animação de ataque de cada herói.
const VISUAIS := {
	"guerreiro": {
		"cena": "res://assets/herois/Knight.glb",
		"esconder": ["1H_Sword_Offhand", "Badge_Shield", "Rectangle_Shield", "Spike_Shield", "2H_Sword"],
		"ataque": "1H_Melee_Attack_Chop",
	},
	"arqueiro": {
		"cena": "res://assets/herois/Rogue_Hooded.glb",
		"esconder": ["Knife_Offhand", "1H_Crossbow", "Knife", "Throwable"],
		"ataque": "2H_Ranged_Shoot",
	},
	"mago": {
		"cena": "res://assets/herois/Mage.glb",
		"esconder": ["Spellbook", "Spellbook_open", "1H_Wand"],
		"ataque": "Spellcast_Shoot",
	},
}

## Monta o modelo 3D de um herói e o anel com a cor dele. Pés em y = 0, frente em -Z.
static func construir(raiz: Node3D, id: String, cor: Color) -> Node3D:
	var v: Dictionary = VISUAIS[id]
	Pecas.toro(raiz, 0.75, 0.9, cor, Vector3(0.0, 0.08, 0.0))
	# Os modelos olham para +Z; o jogo considera a frente em -Z.
	var modelo := Modelos.criar(raiz, v["cena"], 1.15, Vector3.ZERO, PI)
	Modelos.esconder(modelo, v["esconder"])
	return modelo
