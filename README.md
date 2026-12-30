# ECLIPSE: O Último Foco

**ECLIPSE: O Último Foco** é uma aventura original de exploração e combate em 3D, desenvolvida na Godot 4.8. O projeto será entregue como aplicativo Android instalável (APK), sem versão de navegador ou de PC.

## Direção do jogo

A proposta é uma aventura 3D de fantasia sombria com identidade própria: ruínas antigas, cavernas enormes, iluminação atmosférica, cristais luminosos, personagens com silhuetas marcantes e combate responsivo. A intenção é fugir de visual 8-bit, pixel art ou plataforma infantil.

## Conteúdo atual do protótipo

- Nero, inimigos, itens e chefe construídos com geometria 3D procedural.
- Caverna com plataformas, colunas, arcos, cristais, cogumelos e iluminação.
- Movimento, salto duplo, esquiva e pulso de ressonância.
- Fragmentos colecionáveis, checkpoints e salvamento local.
- Telas de início, pausa, derrota e conclusão.
- Controles por toque para celular.
- Ícone vetorial original do Eclipse.

## Estrutura

- `project.godot`: configuração e identidade.
- `icon.svg`: ícone vetorial.
- `scenes/main.tscn`: cena inicial.
- `scripts/game.gd`: mundo, modelos, controles e interface.
- `export_presets.cfg`: exportação Android arm64.
- `.github/workflows/build-native.yml`: compilação automática do APK.

## APK Android

O GitHub Actions gera o artefato `Eclipse-Android-APK` quando a compilação termina com sucesso. O arquivo ainda precisa ser compilado e testado em um aparelho Android antes de ser considerado pronto para distribuição.

## Versão

**0.4.0** — foco exclusivo em Android.
