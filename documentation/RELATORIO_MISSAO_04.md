# Missão 04 — Reconstrução completa do mapa

## Implementado

- Arena de 240 × 240 unidades com três rotas largas conectando as bases, rota central diagonal e trilhas secundárias ligando as selvas; os caminhos das ondas usam os mesmos traçados principais.
- Duas fortalezas nas extremidades, com castelos ampliados, zonas de nascimento, cristais, bandeiras e seis torres por equipe. Torres e nexos têm colisores físicos.
- Rio central com shader animado, margens de pedras/plantas e três pontes alinhadas às rotas. Movimento de herói testado atravessando o rio; estruturas bloqueiam o movimento físico.
- Duas regiões de selva, acampamentos com pontos de nascimento de monstros neutros, rochas, ruínas ambientais, árvores, arbustos, flores e relevo nas bordas.
- Vegetação/cenário agrupados em MultiMesh; a construção medida pela suíte contém 7.630 instâncias. Câmera e limites de movimento ampliados, mantendo toque e joystick.

## Assets e licenças

Não foram baixados nem adicionados assets de terceiros nesta missão. O mapa reutiliza os recursos já catalogados em `ASSET_CATALOG.md`: castelos, torres, rochas, árvores, montanhas e bandeiras do KayKit Medieval Hexagon Pack, além de vegetação do KayKit Halloween Bits. As cópias das licenças incluídas no repositório identificam ambos os packs como CC0 1.0; consulte `ASSET_LICENSES.md` e `project/assets/licencas/`. Texturas, shaders, pontes e vegetação procedural são conteúdo original do projeto.

## Verificações executadas

- Godot 4.7.2: importação do projeto e execução de `res://tests/run_tests.gd` — **0 falhas**, incluindo carregamento de recursos, rotas, posições, colisores, cena principal e configuração GL Compatibility.
- Auditoria explícita: o herói percorre integralmente os três traçados azul-base → vermelho-base.
- Auditoria da entrada mobile: joystick configurado e a física de movimento foi executada em cena.
- Execução gráfica em Xvfb/Mesa Compatibility: travessia do rio passou (posição final z=5,00) e colisão com torre passou (z=56,07).
- Capturas geradas em `documentation/evidencias/mapa_aereo.png` e `documentation/evidencias/mapa_jogo.png`.

## Limitações de validação

Não foi feito exporte APK nem teste em dispositivo Android: este ambiente não tem Android SDK nem templates de exportação instalados. A contagem MultiMesh e a renderização Compatibility foram verificadas, mas FPS, memória e temperatura em hardware móvel continuam sem medição.
