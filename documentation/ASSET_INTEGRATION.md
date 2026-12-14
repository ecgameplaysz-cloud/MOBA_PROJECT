# Integração

| Recurso | Onde aparece | Código |
|---|---|---|
| Heróis animados | escolha do herói | `characters/modelo_heroi.gd`, `heroi.gd` |
| Minions | lanes | `characters/minion.gd` |
| Guardião (monstro neutro) | acampamentos nas duas selvas | `characters/guardiao.gd`, `environments/mapa.gd` |
| Torres, nexos, cristais e colisões | rotas e fortalezas nas extremidades | `characters/estrutura.gd`, `environments/cristal.gd` |
| Três rotas, trilhas secundárias, rio e pontes | arena de 240 × 240 | `environments/mapa.gd`, `systems/ondas.gd` |
| Árvores, arbustos, pedras, plantas do rio, montanhas, bandeiras | instanciados por MultiMesh | `environments/mapa.gd`, `systems/instancias.gd` |
| Flecha, fogo, energia, impactos, explosões | ataques e destruição | `systems/efeitos.gd` |
| Vitrine | `environments/demonstracao.tscn` | `demonstracao.gd` |

Pastas: mantidas as que já existiam (`herois`, `minions`, `cenario`, `texturas`); novas: `monstros`, `natureza`, `efeitos`, `licencas`.

## Mudanças de jogo (pequenas)
- Guardião: 300 de vida, 20 de dano. Só ataca depois de apanhar; desiste se o herói se afastar 7 m do acampamento; volta 30 s depois de morrer. Minions e torres o ignoram.
- Herói nasce ao lado do nexo (antes ficava escondido atrás do castelo).
- Castelo do nexo menor (escala 2.1 para 1.35). Raio e altura de toque não mudaram.
- Efeitos são só visuais: o dano continua imediato.
- Arena ampliada de 40 × 72 para 240 × 240; as ondas seguem os mesmos traçados sinuosos usados pelo terreno.
- O herói mantém toque/joystick; seu movimento físico agora respeita colisões das torres e nexos.

## Baixar os assets de novo
`python3 tools/baixar_assets.py` (commits fixos; não sobrescreve arquivo diferente).
Para o Godot importar depois: abrir o projeto ou `godot --headless --path project --import`.
