# Mudanças

## 0.8.0
- Controles mobile preparados na HUD: joystick virtual e botão de habilidade.
- Estrutura de habilidade ativa incluída nos três perfis de herói.
- Recarga de habilidades exibida no HUD.
- Joystick cancela ataques em curso e move o herói continuamente dentro dos limites do mapa.

## 0.7.0
- Guardião da selva (monstro neutro) com animações de andar, atacar e morrer.
- Efeitos mágicos: flecha, bola de fogo, tiro das torres, impactos e explosões.
- Animação de morte para heróis e minions.
- Arbustos, grama, flores, plantas no rio, montanhas, pinheiros e árvores secas no lado vermelho, bandeiras e cristais.
- Menos chamadas de desenho (677 para 353 na medição).
- Herói não nasce mais escondido atrás do castelo.
- Inventário, catálogo, licenças e script de download dos assets.

## 0.6.0
- Heróis 3D animados (parado, correndo, atacando) no lugar dos blocos.
- Minions e boneco de treino viraram esqueletos animados, com a cor do time.
- Torres, nexos, árvores e pedras em 3D; mata fechada em volta do mapa no lugar dos muros.
- Chão com textura de grama, terra e pedra; rio com água animada.
- Sombras, iluminação nova, câmera mais próxima e barra de vida redesenhada.
- Modelos CC0 de Kay Lousberg (project/assets/CREDITOS.md).

## 0.5.0
- Minions: ondas de 3 por lane, para os dois times, a cada 30 s (a primeira sai 3 s depois do início). Limite de 18 vivos por time.
- Minions seguem a lane até o nexo inimigo e atacam minions, herói e estruturas pelo caminho.
- Torres dos dois times atacam, priorizando minions (antes, só as vermelhas atacavam, e só o herói).
- O herói pode tocar em um minion inimigo para atacá-lo.
- Ao fim da partida, minions, torres e herói param.

## 0.4.0
- Mapa completo montado por código: chão, rio, 3 lanes, bases azul e vermelha, muros e floresta (50 árvores).
- 12 torres (6 por time, 2 por lane) e 2 nexos (bases). Torres vermelhas atacam o herói ao alcance.
- 3 heróis com modelo 3D próprio e perfil de jogo: Guerreiro (tanque), Arqueiro (longo alcance), Mago (dano alto).
- Tela de escolha do herói e barra de vida do herói.
- Herói derrotado reaparece na base depois de 5 s.
- Destruir o nexo vermelho dá VITÓRIA; o azul, DERROTA.
- Boneco de treino perto da base azul.
- Toque na tela agora também funciona nos botões (emulação de mouse ativada).

## 0.3.0
- Alvo vermelho com vida e ataque básico do herói.

## 0.2.0
- Herói jogável, toque para mover, câmera que acompanha.

## 0.1.0
- Infraestrutura inicial: Godot 4.7.2, testes e APK de depuração.
