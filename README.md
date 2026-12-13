# BRAVAK
MOBA 3D original para Android. Godot 4.7.2, GDScript, renderização GL Compatibility.

- `project/`: projeto Godot (assets, characters, environments, interface, scripts, systems e testes)
- `documentation/`: guia pelo celular e relatório
- `.github/workflows/android.yml`: testes e APK
- `android/debug.keystore`: chave só de depuração (senha padrão `android`). Nunca usar para publicar.

O jogo é uma partida local contra IA; multiplayer não está implementado. A Missão 03 adiciona perfis gráficos, defesa/dano tipado, mana, experiência e uma cena de carregamento. O artefato Android só é publicado pelo Actions após as alterações serem enviadas ao GitHub.

- Guia para Android: `documentation/GUIA_CELULAR.md`
- Arquitetura e limites atuais: `documentation/ARQUITETURA_MISSAO_03.md`
- Tela de carregamento: coloque a imagem original em `project/assets/interface/bravak_loading.png`.
