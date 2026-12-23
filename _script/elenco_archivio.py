#!/usr/bin/env python3
"""Crea _data/archive.yml leggendo le cartelle pubbliche di pCloud.

Uso, dalla cartella principale del repository:  python3 _script/elenco_archivio.py

Serve solo finché i file sono su pCloud. Con i file altrove si modifica a mano
_data/archive.yml. Le esclusioni stanno in _data/archive_esclusi.yml e si applicano
quando il sito viene costruito; qui si saltano solo le cartelle escluse per intero.
"""
import json
import re
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from email.utils import parsedate_to_datetime

BASE = "https://filedn.com/lAHAHtmqjaTjJxFAtUSMfN8/files/"
# cartella nell'indice -> cartella su pCloud
RADICI = {"": "archive", "apps": "apps", "sources": "sources"}


with open("_data/archive_esclusi.yml", encoding="utf-8") as f:
    ESCLUSI = set(re.findall(r'^- "(.+)"', f.read(), re.M))


def scarica(percorso):
    for tentativo in range(4):
        try:
            with urllib.request.urlopen(BASE + urllib.parse.quote(percorso), timeout=40) as r:
                return r.read().decode("utf-8", "replace")
        except OSError as errore:
            ultimo = errore
    raise SystemExit(f"Non riesco a leggere {percorso}: {ultimo}")


def leggi(cartella, origine):
    """Restituisce (file, sottocartelle) di una cartella."""
    testo = scarica(origine + "/")
    m = re.search(r"var directLinkData=(\{.*?\n\});", testo, re.S)
    voci = []
    if m:
        for v in json.loads(m.group(1))["content"]:
            data = parsedate_to_datetime(v["modified"]).strftime("%Y-%m-%d")
            voci.append((v["name"], v.get("size"), data))
    else:
        # Cartella con una propria pagina indice: pCloud non la elenca,
        # ma dentro c'è il vecchio elenco FTP `.listing`.
        for riga in scarica(origine + "/.listing").splitlines():
            m = re.match(r"([d-])\S+\s+\d+\s+\S+\s+\S+\s+(\d+) (\w{3} [ \d]\d {2}\d{4}) (.+)", riga)
            if m:
                data = datetime.strptime(m[3], "%b %d %Y").strftime("%Y-%m-%d")
                voci.append((m[4], None if m[1] == "d" else int(m[2]), data))
    voci = sorted((v for v in voci if not v[0].startswith(".")), key=lambda v: v[0].lower())
    return [v for v in voci if v[1] is not None], [v[0] for v in voci if v[1] is None]


def main():
    elenco = {}
    da_leggere = list(RADICI.items())
    with ThreadPoolExecutor(8) as gruppo:
        while da_leggere:
            esiti = list(gruppo.map(lambda x: leggi(*x), da_leggere))
            prossime = []
            for (cartella, origine), (file, sotto) in zip(da_leggere, esiti):
                elenco[cartella] = file
                for s in sotto:
                    if f"{cartella}/{s}".lstrip("/") in ESCLUSI:
                        continue
                    prossime.append((f"{cartella}/{s}".lstrip("/"), f"{origine}/{s}"))
            da_leggere = prossime

    testo = lambda s: json.dumps(s, ensure_ascii=False)
    righe = [
        "# Elenco dell'archivio: da qui nascono le pagine in /archive/, una per cartella.",
        "# `cartella` è il percorso dentro `archive_url` (_config.yml).",
        "# Creato da _script/elenco_archivio.py; si può anche modificare a mano.",
        "",
    ]
    for cartella in sorted(elenco, key=str.lower):
        righe.append(f"- cartella: {testo(cartella)}")
        if elenco[cartella]:
            righe.append("  file:")
            righe += [f"    - {{nome: {testo(n)}, byte: {b}, data: {d}}}" for n, b, d in elenco[cartella]]
    with open("_data/archive.yml", "w", encoding="utf-8") as f:
        f.write("\n".join(righe) + "\n")
    print(f"{len(elenco)} cartelle, {sum(map(len, elenco.values()))} file")


if __name__ == "__main__":
    main()
