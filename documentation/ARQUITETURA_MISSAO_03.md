# BRAVAK — arquitetura e estado da Missão 03

## Sistemas atuais

- `scripts/main.gd`: inicia a partida local, liga HUD, herói, mapa e ondas, e controla vitória/derrota.
- `characters/heroi.gd`: atributos por classe, movimentação, ataque, mana, habilidade ativa, experiência, níveis, morte e renascimento.
- `systems/herois_dados.gd`: dados-base do Guerreiro, Arqueiro e Mago.
- `systems/combate.gd`: cálculo compartilhado de distância, dano e mitigação por defesa.
- `systems/ondas.gd`: cria ondas e atualiza os minions aliados/inimigos em ciclos de IA de 100 ms.
- `environments/mapa.gd`: atualiza torres e guardiões em ciclos de IA de 100 ms e monta o mapa com MultiMesh.
- `systems/graficos.gd`: persiste os perfis Baixo, Médio e Alto em `user://config.cfg`; o padrão é Médio.
- `interface/hud.gd`: seleção de classe, controles de toque, vida, mana, nível, experiência e perfil gráfico.
- `environments/loading_screen.tscn`: tela inicial assíncrona com transição e indicador de progresso.

## Arte oficial de carregamento

A arte fornecida deve ser copiada sem alterações para:

`project/assets/interface/bravak_loading.png`

A cena usa a textura local mantendo a proporção e preenchendo o espaço restante com fundo escuro. Se o arquivo não estiver presente, a tela informa o caminho esperado; nenhuma arte genérica é usada como substituta.

## Exportação e testes Android

O workflow `.github/workflows/android.yml` executa os testes headless e exporta um APK de depuração, que publica como artefato `moba-apk` por sete dias. O fluxo exige que os arquivos da Missão 03 estejam no GitHub; executar localmente ou apenas editar a branch não cria um artefato remoto. A chave incluída é somente para depuração e não serve para publicação.

## Limites que permanecem

- O jogo é local contra IA. Não existe multiplayer implementado.
- Cada classe ainda possui somente uma habilidade ativa; três habilidades, suprema, pausa, minimapa e reinício de partida não estão implementados.
- Os efeitos são visuais e ainda são instanciados por evento; pooling de projéteis/partículas não foi adicionado.
- A cena de loading está integrada, mas depende do arquivo de arte indicado acima para exibir a imagem original.
- Os perfis alteram sombras, MSAA e escala 3D; não há ainda benchmark de CPU/RAM ou medição em aparelho Android.
