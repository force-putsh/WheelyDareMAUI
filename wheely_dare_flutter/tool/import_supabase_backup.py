"""
Convertit un dump PostgreSQL `truth_or_dare` (format pg_dumpall texte / COPY TSV)
en challenges_seed.json compatible avec WheelyDare Flutter.

Mapping difficulty -> category:
    easy   -> soft
    medium -> party
    hard   -> couple

Usage:
    python tool/import_supabase_backup.py <chemin/dump.backup> [chemin/seed.json]
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

DIFFICULTY_TO_CATEGORY = {
    "easy": "soft",
    "medium": "party",
    "hard": "couple",
}

# PostgreSQL COPY decode: \\, \t, \n, \r, \b, \f, \v
TSV_ESCAPES = {
    "\\\\": "\\",
    "\\t": "\t",
    "\\n": "\n",
    "\\r": "\r",
    "\\b": "\b",
    "\\f": "\f",
    "\\v": "\v",
}


def decode_tsv(value: str) -> str:
    out = []
    i = 0
    while i < len(value):
        ch = value[i]
        if ch == "\\" and i + 1 < len(value):
            esc = value[i : i + 2]
            out.append(TSV_ESCAPES.get(esc, value[i + 1]))
            i += 2
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def extract_copy_block(content: str, table_marker: str) -> list[str]:
    lines = content.splitlines()
    start = None
    for idx, line in enumerate(lines):
        if line.startswith(table_marker):
            start = idx + 1
            break
    if start is None:
        raise SystemExit(f"Marqueur introuvable: {table_marker}")
    end = None
    for idx in range(start, len(lines)):
        if lines[idx] == "\\.":
            end = idx
            break
    if end is None:
        raise SystemExit("Fin de bloc COPY (\\.) introuvable")
    return lines[start:end]


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    src = Path(sys.argv[1])
    dst = Path(sys.argv[2]) if len(sys.argv) >= 3 else Path(
        "assets/data/challenges_seed.json"
    )

    raw = src.read_text(encoding="utf-8", errors="replace")
    rows = extract_copy_block(
        raw,
        "COPY public.truth_or_dare (id, type, content, difficulty, created_at) FROM stdin;",
    )

    seen: set[str] = set()
    challenges: list[dict] = []
    skipped_dupes = 0
    skipped_bad = 0

    for line in rows:
        parts = line.split("\t")
        if len(parts) < 5:
            skipped_bad += 1
            continue
        _id, kind, content, difficulty, _created = parts[:5]
        kind = kind.strip().lower()
        difficulty = difficulty.strip().lower()
        text = decode_tsv(content).strip()
        if not text or kind not in ("truth", "dare"):
            skipped_bad += 1
            continue
        if difficulty not in DIFFICULTY_TO_CATEGORY:
            difficulty = "medium"
        # Dédoublonner par (type, text)
        key = f"{kind}|{text.lower()}"
        if key in seen:
            skipped_dupes += 1
            continue
        seen.add(key)
        challenges.append(
            {
                "type": kind,
                "difficulty": difficulty,
                "category": DIFFICULTY_TO_CATEGORY[difficulty],
                "text": text,
            }
        )

    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(
        json.dumps(challenges, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    by_kind: dict[str, int] = {}
    by_diff: dict[str, int] = {}
    for c in challenges:
        by_kind[c["type"]] = by_kind.get(c["type"], 0) + 1
        by_diff[c["difficulty"]] = by_diff.get(c["difficulty"], 0) + 1

    print(f"Écrit : {dst} ({len(challenges)} défis)")
    print(f"  par type:       {by_kind}")
    print(f"  par difficulté: {by_diff}")
    if skipped_dupes:
        print(f"  doublons ignorés: {skipped_dupes}")
    if skipped_bad:
        print(f"  lignes invalides ignorées: {skipped_bad}")


if __name__ == "__main__":
    main()
