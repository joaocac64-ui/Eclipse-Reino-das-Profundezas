# Eclipse — Reino das Profundezas

**Eclipse é um projeto de jogo nativo 3D**, feito na Godot 4.8. A versão principal não é um site nem depende de navegador.

O projeto gera dois aplicativos separados:
- **Android:** APK arm64 para instalar e testar em celulares compatíveis.
- **Windows:** executável para PC 64 bits.

## O jogo

A aventura é uma plataforma 3D de exploração lateral. O personagem Nero percorre ruínas subterrâneas, encontra seis focos de luz, ativa pontos de salvamento, supera criaturas fantásticas e chega ao Guardião do Eclipse.

### Recursos presentes na base nativa

- Personagem e criaturas montados com malhas 3D criadas por código.
- Cenários com cavernas, colunas, arcos, cristais, cogumelos luminosos e plataformas.
- Movimento lateral, salto duplo, esquiva e pulso de ressonância.
- Fragmentos colecionáveis, pontos de salvamento e progresso local.
- Guardião final, barra de progresso e telas de início, pausa, derrota e conclusão.
- Interface e botões de toque para Android; teclado no PC.

## Controles

| Ação | Android | PC |
|---|---|---|
| Mover | ◀ ▶ | A / D ou setas |
| Saltar / salto duplo | ↑ | Espaço, W ou ↑ |
| Pulso de luz | ✦ | J ou F |
| Esquiva | ➤ | K |
| Pausar | botão Ⅱ | Esc ou P |

## Arquivos principais

- project.godot: configuração do aplicativo Godot.
- scenes/main.tscn: cena inicial.
- scripts/game.gd: jogo, modelos 3D procedurais, controles e interface.
- export_presets.cfg: presets Android e Windows.
- .github/workflows/build-native.yml: automação para montar os dois aplicativos.

## Como obter os aplicativos

Cada envio para a branch main inicia uma compilação pelo GitHub Actions. Quando ela terminar, a execução disponibiliza dois artefatos: **Eclipse-Android-APK** e **Eclipse-Windows**.

O APK é uma compilação de teste assinada para instalação direta. Para publicar na Google Play, é necessário gerar um Android App Bundle (AAB), assinar com uma chave privada de lançamento e concluir o cadastro e as etapas da loja. A chave privada não deve ser colocada neste repositório.

## Versão

0.2.0 — primeira migração para a base nativa Godot 4.8.
