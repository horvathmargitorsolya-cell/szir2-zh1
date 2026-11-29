# Szakellátási Informatikai Rendszerek II. — 1. ZH felkészítő

Magyar nyelvű, LuaLaTeX alapú elméleti jegyzet, önellenőrző kérdéssor és tanulási ütemterv a **Szakellátási Informatikai Rendszerek II.** (1–7. előadás) anyagához.

## Kimeneti PDF-ek

| Főfájl | Kimenet | Tartalom |
|---|---|---|
| `main-theory.tex` | `main-theory.pdf` | Teljes elméleti jegyzet rövid válaszos ZH-kérdésekkel, ábrákkal, példákkal, összefoglaló táblákkal, 20–30 perces szóbeli vázlattal és fogalomtárral. |
| `main-theory-blank.tex` | `main-theory-blank.pdf` | Önellenőrző kérdéssor megoldások nélkül (`\showsolutionsfalse`) az aktív felidézéshez. |

## Fordítás és tisztítás

A két PDF fordítása LuaLaTeX-hel (kétszeri futtatással a tartalomjegyzékhez):

```bash
lualatex -interaction=nonstopmode main-theory.tex
lualatex -interaction=nonstopmode main-theory.tex
lualatex -interaction=nonstopmode main-theory-blank.tex
lualatex -interaction=nonstopmode main-theory-blank.tex
```

Segédfájlok törlése:

```bash
rm -f *.aux *.log *.toc *.out *.fls *.fdb_latexmk
```

## Interaktív flashcardok

A [flashcards/index.html](flashcards/index.html) önálló, internetkapcsolat nélkül megnyitható HTML flashcard-alkalmazás az 1–7. előadás atomi kérdéseivel (`1.1a`–`7.6c`) és a 8. fejezet fogalompárjaival, valamint rövidítéseivel (`8.1a`–`8.2s`), fejezetszűrővel, keresővel, kártya/lista nézettel és `localStorage` haladáskövetéssel.

## Mappaszerkezet

- `data/project.tex` — Tárgyadatok (`\subject`, `\coursecode`, `\examtitle`).
- `content/theory.tex` — Az elméleti modulok (`content/t01_*.tex`–`content/t08_*.tex`) összefogása.
- `studyplan.tex` — 1 oldalas vizuális tanulási ütemterv.
- `res/` — A kurzus eredeti előadásdiái (`SZIR_II_2026_1_ea.pdf`–`SZIR_II_2026_7_ea.pdf`).
- `AGENTS.md` — Részletes szerkesztési szabályok, témakör-térkép és forrásbeli hibajegyzék.
