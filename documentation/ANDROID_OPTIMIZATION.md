# Otimização Android

Medido em computador (Godot 4.7.2, Compatibility, 1280x720, renderização por software), partida recém-iniciada, quadro 400:

| | 0.6.0 (antes) | 0.7.0 |
|---|---|---|
| Chamadas de desenho | 677 | 353 |
| Primitivas | 500.857 | 204.340 |
| Objetos | 805 | 481 |

Durante partidas simuladas na 0.7.0, o pico observado foi de 571 chamadas, com muitos minions vivos.

Os números acima são históricos da arena 40 × 72 da versão 0.7.0. Na arena atual (240 × 240), a suíte confirma 7.630 cópias de cenário em MultiMesh; este total não equivale a chamadas de desenho nem substitui uma medição de FPS/dispositivo.

## O que foi feito
- Vegetação, pedras, grama, flores e bandeiras em MultiMesh, divididos em fatias para o corte pela câmera.
- As 7.630 cópias decorativas são agrupadas por malha e fatia, preservando instancing na arena maior.
- Removidos os véus transparentes (segunda passada) de árvores e minions; a cor agora vai no material.
- Sem sombra em grama, arbustos, plantas do rio, mata da borda e montanhas.
- Efeitos com CPUParticles3D, no máximo 24 ao mesmo tempo.

## Pendente
Não há medição de FPS, memória ou temperatura na arena atual nem em celular real. O valor da versão 0.7.0 não deve ser interpretado como benchmark desta reconstrução. Os minions (várias malhas animadas cada) são o próximo alvo se houver lentidão. Falta opção de qualidade baixa.
