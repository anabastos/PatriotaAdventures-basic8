# Gerar o executável do Patriota Adventures

O BASIC8 **interpreta** BASIC — não existe compilar pra código de máquina. O que existe é o
**Player Maker**: ele empacota o disk (código + assets) junto com os runtimes e produz um bundle
executável pra Windows, macOS e Linux.

⚠️ Esse passo roda **dentro do BASIC8**, num desktop (Windows/macOS/Linux). Não dá pra gerar o
binário aqui no servidor — não há BASIC8 headless.

## Passo a passo

1. **Importe o disk** — \`PatriotaAdventures.b8\` (neste repo):
   \`[Head] → Import → From a ".b8" file\`.
2. Na Workshop, assine o disk **"Player Maker"** (é freeware). Ele aparece montado na
   biblioteca do BASIC8.
3. Rode o **Player Maker**, selecione o disk *PatriotaAdventures* e aperte **Enter**.
4. O bundle \`b8p.app\` é criado na pasta do disk, com os binários em:

   | plataforma | binário |
   |---|---|
   | Windows 64-bit | \`b8p.app/Contents/Resources/x64/b8p.exe\` |
   | Windows 32-bit | \`b8p.app/Contents/Resources/x86/b8p.exe\` |
   | macOS | \`b8p.app/Contents/MacOS/b8p\` |
   | Linux 64-bit | \`b8p.app/Contents/Resources/x64/b8p\` |
   | Linux 32-bit | \`b8p.app/Contents/Resources/x86/b8p\` |

5. Atalhos prontos: \`b8p.app/play.exe\` (Windows), \`b8p.app\` (macOS), \`b8p.app/play.sh\` (Linux).

## Customização (opcional)

Dentro de \`b8p.app/Contents/Resources/\`:

- \`icon.png\` — ícone do executável
- \`splash.png\` — splash screen
- \`config.json\` — comportamento:

```json
{
  "player_persist_dir": "BASIC8Player",
  "maximize_window": "true",
  "fix_canvas_ratio": "true",
  "full_screen": "false",
  "pause_on_focus_lost": "false",
  "onscreen_gamepad_enabled": "false"
}
```

## Versão web

A pasta `docs/` já é a versão web: `index.html` carrega o player oficial
(`https://paladin-t.github.io/b8/builds/b8p.js`, em asm.js) e o disk empacotado em `b8p.data`. Pra
atualizar depois de mexer em `content/`, rode `python3 tools/montar_web.py` (não precisa do BASIC8).

Pra uma versão em WebAssembly, use o **HTML Maker** (Workshop) dentro do BASIC8 e marque **WASM**.

## Requisitos do bundle

- Windows: .NET Framework 4.5 (launcher) + Visual C++ 2015 redistributable
- Linux: permissão de execução no launcher
- macOS: sem dependência extra

Fonte: [manual do BASIC8](https://paladin-t.github.io/b8/docs/manual.html) e o guia oficial do
Player Maker na Workshop.
