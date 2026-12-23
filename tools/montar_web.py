#!/usr/bin/env python3
"""Empacota content/ nos dois formatos distribuidos:

- PatriotaAdventures.b8: cartridge para importar no BASIC8
- docs/b8p.data: o mesmo disk no formato que o player web do BASIC8 carrega

Rode depois de qualquer mudanca em content/:  python3 tools/montar_web.py
"""
import zipfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
CONTENT = RAIZ / "content"


def montar(destino, entradas):
    with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as z:
        for nome, origem in entradas:
            # data fixa: sem mudanca em content/, o arquivo gerado sai identico
            info = zipfile.ZipInfo(nome, (1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, origem.read_bytes())
    print(f"{destino.relative_to(RAIZ)}: {destino.stat().st_size} bytes")


arquivos = sorted(p for p in CONTENT.iterdir() if p.is_file())
montar(RAIZ / "PatriotaAdventures.b8", [(p.name, p) for p in arquivos])
montar(
    RAIZ / "docs" / "b8p.data",
    [("templates/main.palette", CONTENT / "main.palette")]
    + [(f"disk/content/{p.name}", p) for p in arquivos],
)
