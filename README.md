# Patriota Adventures

**Jogue no navegador: <https://anabastos.me/PatriotaAdventures-basic8/>**

Bullet hell feito em BASIC8 durante uma live, na pandemia. Foi muito divertido de fazer — e o
resultado é esse aqui: um patriota atirando nos inimigos vermelhos da URSAL em quatro fases.

![Imagem da FIESP](./fiesp.png "Fase 1 - Destruindo a URSAL na FIESP")

## Como jogar

| tecla | ação |
|---|---|
| ← ↑ ↓ → (ou WASD) | mover |

O tiro é automático. No celular, use o direcional que aparece na tela.

- **4 fases**: FIESP (bandeiras), Cuba (bandeiras e foices), Venezuela (bandeiras, com foices vindo dos cantos) e
  China (só foices). A foice aguenta 2 tiros. Cada fase tem de 5 a 6 waves, e a dificuldade
  sobe até a China; passar dela vence o jogo.
- **Ritmo**: as waves (`PHASE_WAVES`), velocidades e intervalos ficam no começo do `main.bas`.
- **Nióbio**: às vezes (10%) um inimigo derruba um zap ao morrer; cada um sobe o nível do tiro (até 3) e no máximo ele
  ainda solta estilhaço.
- **Tiros inimigos**: a bandeira solta glitter pra baixo e a foice mira no patriota.
- 3 vidas por fase, mostradas no topo da tela, com um instante de invencibilidade depois de tomar dano.

## Plot

Um cidadão de bem luta contra a ameaça comunista em seu pais.
Para isso é preciso atirar e matar todos os inimigos vermelhos da URSAL.

## MVP

- [x] Patriota aparecer
- [x] Patriota move
- [x] Patriota atirar
- [x] Patriota move diagonal
- [x] Objeto inimigo
- [x] Colisao tiro x inimigo que tira vida do inimigo
- [x] Intro / Instructions
- [x] Fases
- [x] Pegar bonus (fakenews)
- [x] power upss
- [x] colisao melhor
- [x] Estrilhaco de Tiro
- [x] Inimigo atira
- [x] Colisao inimigo x patriota
- [x] Colisao tiro inimigo x patriota
- [x] Game over
- [x] Comportamento de cada inimigo em cada fase

## O disco (BASIC8)

O BASIC8 é um *fantasy computer* de desktop que interpreta BASIC — não existe compilar pra código
de máquina.

- `content/` é o projeto: `main.bas` (código), `info.json` (metadados) e os assets (`.sprite`,
  `.tiles`, `.map`, `.quantized`).
- `PatriotaAdventures.b8` é o cartridge: um zip desses arquivos. No BASIC8, `Head → Import → From a
  ".b8" file` e o disk aparece pronto pra rodar.
- A versão web (`docs/`, servida no GitHub Pages) roda esse mesmo disk no player web oficial do
  BASIC8. Depois de mudar algo em `content/`, rode `python3 tools/montar_web.py`: ele regera o
  `docs/b8p.data` e o `PatriotaAdventures.b8`.
- Pra gerar um executável (Windows/macOS/Linux) é pelo disk **Player Maker**, dentro do BASIC8 —
  passo a passo no [EXPORT.md](EXPORT.md).

## Estrutura

| caminho | o que é |
|---|---|
| `content/` | o jogo em BASIC8 (`main.bas` + assets) |
| `docs/` | a versão web (página + disk em `b8p.data`) — é o que o GitHub Pages serve |
| `tools/montar_web.py` | regera `docs/b8p.data` e o `.b8` a partir de `content/` |
| `PatriotaAdventures.b8` | o cartridge importável no BASIC8 |
| `EXPORT.md` | como empacotar o executável com o Player Maker |
| `resumo.md` | notas do jogo: plot original, missões e ideias que ficaram de fora |
