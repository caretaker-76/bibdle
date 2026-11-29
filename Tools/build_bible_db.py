#!/usr/bin/env python3
"""Convert a downloaded Bible translation into Bib-dle's asv.sqlite.

Usage:
    python3 Tools/build_bible_db.py <input file> [output .sqlite]

The output defaults to Bibdle/Data/asv.sqlite.

Input can be a SQLite (.db/.sqlite), CSV or JSON file, e.g. the ASV from
https://github.com/scrollmapper/bible_databases . The script looks for book,
chapter, verse and text columns (several common names are accepted) and maps
book names or numbers to Bib-dle's ids 1-66.

Output schema (must match Bibdle/Data/BibleStore.swift):
    verses(book INTEGER, chapter INTEGER, verse INTEGER, text TEXT,
           PRIMARY KEY (book, chapter, verse))
"""

import csv
import json
import os
import re
import sqlite3
import sys

# Keep in sync with Bibdle/Models/Books.swift. Index + 1 = book id.
BOOK_NAMES = [
    "Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy",
    "Joshua", "Judges", "Ruth", "1 Samuel", "2 Samuel",
    "1 Kings", "2 Kings", "1 Chronicles", "2 Chronicles", "Ezra",
    "Nehemiah", "Esther", "Job", "Psalms", "Proverbs",
    "Ecclesiastes", "Song of Solomon", "Isaiah", "Jeremiah", "Lamentations",
    "Ezekiel", "Daniel", "Hosea", "Joel", "Amos",
    "Obadiah", "Jonah", "Micah", "Nahum", "Habakkuk",
    "Zephaniah", "Haggai", "Zechariah", "Malachi",
    "Matthew", "Mark", "Luke", "John", "Acts",
    "Romans", "1 Corinthians", "2 Corinthians", "Galatians", "Ephesians",
    "Philippians", "Colossians", "1 Thessalonians", "2 Thessalonians", "1 Timothy",
    "2 Timothy", "Titus", "Philemon", "Hebrews", "James",
    "1 Peter", "2 Peter", "1 John", "2 John", "3 John",
    "Jude", "Revelation",
]

EXTRA_NAMES = {
    "psalm": 19, "songofsongs": 22, "canticles": 22, "songofsolomon": 22,
    "revelationofjohn": 66, "revelations": 66, "actsoftheapostles": 44,
}

BOOK_KEYS = ("book", "b", "book_id", "bookid", "book_number", "booknumber", "book_name", "bookname")
CHAPTER_KEYS = ("chapter", "c", "chapter_number")
VERSE_KEYS = ("verse", "v", "verse_number")
TEXT_KEYS = ("text", "t", "verse_text", "content")


def normalize(name):
    """'I Samuel', 'First Samuel', '1 Samuel' -> '1samuel'."""
    s = name.strip().lower().replace(".", "").replace(" ", "")
    lookup = normalize_lookup()
    if s in lookup:
        return s
    for prefix, digit in (("iii", "3"), ("ii", "2"), ("i", "1"), ("first", "1"), ("second", "2"), ("third", "3")):
        if s.startswith(prefix) and digit + s[len(prefix):] in lookup:
            return digit + s[len(prefix):]
    return s


_LOOKUP = None


def normalize_lookup():
    global _LOOKUP
    if _LOOKUP is None:
        _LOOKUP = {n.lower().replace(" ", ""): i + 1 for i, n in enumerate(BOOK_NAMES)}
        _LOOKUP.update(EXTRA_NAMES)
    return _LOOKUP


def book_id(value, names_by_number=None):
    """Book number (1-66) or name -> Bib-dle book id."""
    if isinstance(value, int) or (isinstance(value, str) and value.strip().isdigit()):
        n = int(value)
        if names_by_number and n in names_by_number:
            return book_id(names_by_number[n])
        if 1 <= n <= 66:
            return n
        raise ValueError(f"book number out of range: {n}")
    bid = normalize_lookup().get(normalize(str(value)))
    if bid is None:
        raise ValueError(f"unknown book name: {value!r}")
    return bid


def pick(keys, candidates):
    lowered = {k.lower(): k for k in keys}
    for c in candidates:
        if c in lowered:
            return lowered[c]
    return None


def clean(text):
    text = re.sub(r"<[^>]+>", "", str(text))  # strip HTML-style tags
    text = re.sub(r"`([^`']*)'", r"\1", text)  # ASV supplied-word markers: `them' -> them
    return re.sub(r"\s+", " ", text).strip()


def is_placeholder(text):
    """Empty verses or bare '[]' placeholders (e.g. 3 John 1:15, whose text is in 1:14)."""
    return not re.sub(r"[\[\]{}\s]", "", text)


def rows_from_dicts(dicts, names_by_number=None):
    dicts = list(dicts)
    if not dicts:
        return
    keys = dicts[0].keys()
    bk, ck, vk, tk = (pick(keys, k) for k in (BOOK_KEYS, CHAPTER_KEYS, VERSE_KEYS, TEXT_KEYS))
    if None in (bk, ck, vk, tk):
        raise SystemExit(f"Could not find book/chapter/verse/text columns in: {list(keys)}")
    for d in dicts:
        yield book_id(d[bk], names_by_number), int(d[ck]), int(d[vk]), clean(d[tk])


def read_sqlite(path):
    con = sqlite3.connect(path)
    tables = [r[0] for r in con.execute("SELECT name FROM sqlite_master WHERE type='table'")]
    # Optional books table (id -> name), e.g. scrollmapper's <TRANS>_books.
    names_by_number = None
    for t in tables:
        cols = [r[1].lower() for r in con.execute(f'PRAGMA table_info("{t}")')]
        if t.lower().endswith("books") and "id" in cols and "name" in cols:
            names_by_number = {i: n for i, n in con.execute(f'SELECT id, name FROM "{t}"')}
    for t in tables:
        cur = con.execute(f'SELECT * FROM "{t}"')
        cols = [d[0] for d in cur.description]
        if all(pick(cols, k) for k in (BOOK_KEYS, CHAPTER_KEYS, VERSE_KEYS, TEXT_KEYS)):
            print(f"Reading table {t}")
            return list(rows_from_dicts((dict(zip(cols, r)) for r in cur), names_by_number))
    raise SystemExit(f"No verse table found in {path} (tables: {tables})")


def read_csv(path):
    with open(path, newline="", encoding="utf-8-sig") as f:
        return list(rows_from_dicts(csv.DictReader(f)))


def read_json(path):
    with open(path, encoding="utf-8-sig") as f:
        data = json.load(f)
    # Nested: {"books": [{"name": ..., "chapters": [{"chapter": n, "verses": [{"verse": n, "text": ...}]}]}]}
    if isinstance(data, dict) and isinstance(data.get("books"), list):
        rows = []
        for i, book in enumerate(data["books"]):
            bid = book_id(book.get("name") or book.get("book") or i + 1)
            for ci, chapter in enumerate(book["chapters"]):
                cnum = int(chapter.get("chapter", ci + 1)) if isinstance(chapter, dict) else ci + 1
                verses = chapter["verses"] if isinstance(chapter, dict) else chapter
                for vi, verse in enumerate(verses):
                    if isinstance(verse, dict):
                        rows.append((bid, cnum, int(verse.get("verse", vi + 1)), clean(verse["text"])))
                    else:
                        rows.append((bid, cnum, vi + 1, clean(verse)))
        return rows
    # Old scrollmapper: {"resultset": {"row": [{"field": [id, b, c, v, t]}]}}
    if isinstance(data, dict) and "resultset" in data:
        return [(book_id(f[1]), int(f[2]), int(f[3]), clean(f[4]))
                for f in (r["field"] for r in data["resultset"]["row"])]
    # Flat list of verse objects.
    if isinstance(data, list):
        return list(rows_from_dicts(data))
    raise SystemExit("Unrecognized JSON layout")


def write_db(rows, out_path):
    if os.path.exists(out_path):
        os.remove(out_path)
    con = sqlite3.connect(out_path)
    con.execute("""CREATE TABLE verses (
        book    INTEGER NOT NULL,
        chapter INTEGER NOT NULL,
        verse   INTEGER NOT NULL,
        text    TEXT    NOT NULL,
        PRIMARY KEY (book, chapter, verse)
    ) WITHOUT ROWID""")
    con.executemany("INSERT OR REPLACE INTO verses VALUES (?, ?, ?, ?)", rows)
    con.commit()
    con.execute("VACUUM")
    con.close()


def report(rows):
    books = {r[0] for r in rows}
    chapters = {(r[0], r[1]) for r in rows}
    empty = sum(1 for r in rows if not r[3])
    braces = sum(1 for r in rows if "{" in r[3] or "[" in r[3])
    print(f"Verses: {len(rows)}  Books: {len(books)}  Chapters: {len(chapters)}")
    if len(books) != 66:
        missing = [BOOK_NAMES[i - 1] for i in range(1, 67) if i not in books]
        shown = ", ".join(missing[:8]) + (" ..." if len(missing) > 8 else "")
        print(f"WARNING: expected 66 books; {len(missing)} missing: {shown}")
    if len(chapters) != 1189:
        print(f"WARNING: expected 1,189 chapters, got {len(chapters)}")
    if empty:
        print(f"WARNING: {empty} verses have empty text")
    if braces:
        print(f"NOTE: {braces} verses contain {{ or [ - check for leftover notes/markup")


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    src = sys.argv[1]
    here = os.path.dirname(os.path.abspath(__file__))
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(here, "..", "Bibdle", "Data", "asv.sqlite")
    ext = os.path.splitext(src)[1].lower()
    if ext in (".db", ".sqlite", ".sqlite3"):
        rows = read_sqlite(src)
    elif ext == ".csv":
        rows = read_csv(src)
    elif ext == ".json":
        rows = read_json(src)
    else:
        raise SystemExit(f"Unsupported file type: {ext}")
    dropped = [r for r in rows if is_placeholder(r[3])]
    for b, c, v, _ in dropped:
        print(f"Dropped empty placeholder verse: {BOOK_NAMES[b - 1]} {c}:{v}")
    rows = [r for r in rows if not is_placeholder(r[3])]
    rows.sort(key=lambda r: r[:3])
    report(rows)
    write_db(rows, out)
    print(f"Wrote {os.path.normpath(out)}")


if __name__ == "__main__":
    main()
