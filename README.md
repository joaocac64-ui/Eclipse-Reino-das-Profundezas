# Eclipse — Reino das Profundezas

**Eclipse** é um jogo original de plataforma e exploração 3D em uma região subterrânea. O cenário, o protagonista, os inimigos, os cristais, a arma e o Guardião são montados com geometria 3D diretamente no JavaScript. O projeto não depende de modelos 3D baixados de bibliotecas de assets.

## O que já está no protótipo

- Quatro regiões com ambientes de cavernas, ruínas, cristais, raízes, colunas e arcos.
- Protagonista original e arma flutuante **Sino de Ressonância**.
- Criaturas com patrulha, dano e animações simples.
- Salto duplo, esquiva temporária e combate.
- Seis luzes colecionáveis e dois pontos de salvamento.
- Guardião do Eclipse como desafio final, com barra de vida e projéteis.
- Menu inicial, pausa, derrota e vitória.
- Salvamento local do ponto de controle e das luzes encontradas neste aparelho.
- Controles de toque para celular e teclado para computador.

## Controles

| Ação | Teclado | Celular |
|---|---|---|
| Mover | A / D ou ← / → | Botões ◀ e ▶ |
| Pular / salto duplo | Espaço, W ou ↑ | Botão ↑ (toque duas vezes) |
| Atacar | J ou F | Botão ✦ |
| Esquivar | K ou Shift | Botão ➤ |
| Pausar | Esc ou P | Botão PAUSAR |

## Executar

Abra o projeto em um servidor web estático. O Three.js 0.170.0 é carregado pelo CDN do jsDelivr, então a primeira abertura precisa de conexão com a internet. Os modelos e cenários 3D são gerados pelo próprio código do jogo.

## Publicar com GitHub Pages

1. Abra **Settings → Pages** neste repositório.
2. Em **Build and deployment**, escolha **Deploy from a branch**.
3. Selecione a branch **main** e a pasta **/(root)**.
4. Salve. O GitHub mostrará o endereço público quando a publicação terminar.

## Tecnologias

- HTML, CSS e JavaScript
- Three.js 0.170.0
- Geometria procedural e materiais 3D
