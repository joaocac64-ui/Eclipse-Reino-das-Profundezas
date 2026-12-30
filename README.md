# ECLIPSE: O Último Foco

<p align="center">
  <img src="icon.svg" alt="Símbolo do Eclipse" width="180">
</p>

**ECLIPSE: O Último Foco** é uma aventura original de plataforma e exploração 3D, feita na Godot 4.8. O projeto é nativo: não depende de navegador.

O objetivo do projeto é gerar dois aplicativos instaláveis:
- **Android:** APK arm64 para celulares compatíveis.
- **Windows:** executável para PCs 64 bits.

## A aventura

Nero atravessa ruínas subterrâneas onde a luz está desaparecendo. Explore quatro regiões, encontre seis focos luminosos, ative pontos de salvamento, enfrente criaturas e alcance o Guardião do Eclipse.

## O que já existe no projeto

- Personagem Nero, inimigos, itens e chefe montados com geometria 3D criada por código.
- Caverna com plataformas, colunas, arcos, cristais, cogumelos e luzes.
- Movimento lateral, salto duplo, esquiva e pulso de ressonância.
- Seis fragmentos colecionáveis, checkpoints e salvamento local.
- Interface de início, pausa, derrota e conclusão.
- Botões de toque no Android e teclado no Windows.
- Ícone vetorial original aplicado à configuração do aplicativo.

## Controles

| Ação | Android | PC |
|---|---|---|
| Mover | ◀ ▶ | A / D ou setas |
| Saltar / salto duplo | ↑ | Espaço, W ou ↑ |
| Pulso de luz | ✦ | J ou F |
| Esquiva | ➤ | K |
| Pausar | botão Ⅱ | Esc ou P |

## Estrutura

- `project.godot`: configuração do jogo e identidade do aplicativo.
- `icon.svg`: símbolo vetorial do Eclipse.
- `scenes/main.tscn`: cena inicial.
- `scripts/game.gd`: mundo, modelos 3D, controles e interface.
- `export_presets.cfg`: exportação Android e Windows.
- `.github/workflows/build-native.yml`: automação de compilação.

## Compilação

O GitHub Actions tenta gerar:
- `Eclipse-Android-APK`
- `Eclipse-Windows`

Os arquivos só estarão disponíveis para instalação depois que a compilação terminar com sucesso. O projeto ainda precisa passar por validação real no Android e no Windows; não considere uma compilação iniciada como prova de que o jogo já está pronto.

## Versão

**0.3.0** — nova identidade, ícone vetorial e nome final do jogo.
