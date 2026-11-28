# LaTeX (LuaLaTeX) Study Guide Template

Egyetlen közös LaTeX-forrásból **legfeljebb négy moduláris PDF-et** fordító, magyar nyelvű ZH- és vizsgafelkészítő sablon (`lualatex` célplatformmal). Ha egy tárgyhoz valamelyik PDF-típusra nincs szükség, az nyugodtan elhagyható.

## Kimeneti PDF-ek

| Főfájl | Kimenet | Tartalom |
|---|---|---|
| `main-list.tex` | `main-list.pdf` | Kompakt feladatgyűjtemény megoldások nélkül + tartalomjegyzék + 1 oldalas tanulási ütemterv. |
| `main-blank.tex` | `main-blank.pdf` | Gyakorló munkafüzet: oldalanként 1 feladat fehér kártyán, 5 mm-es kockás rácsháttéren, a jobb felső sarokban kipipálható körrel, két-szintű PDF könyvjelzőkkel. |
| `main-solution.tex` | `main-solution.pdf` | Ugyanazok a feladatok közvetlenül az alfeladatok alá szedett, kék (`solcolor`) ZH-kész megoldásokkal. |
| `main-theory.tex` | `main-theory.pdf` | Elméleti kérdések, levezetések és tömör képlet-/módszer-összefoglaló (`content/theory.tex`). |

A `learntime.lua` modul a forrásfájlok `\section`, `\begin{exercise}[<perc>]` és `\addlearntime{<perc>}` jelöléseiből automatikusan számolja ki a `studyplan.tex` összesített (gyakorlat + elmélet) tanulási idejét és az 5 / 7 / 9 napos napi átlagokat (hiányzó `content.tex` vagy `content/theory.tex` esetén automatikusan `0`-t ad vissza).

## Gyorsindítás új tárgyhoz

1. A GitHubon kattints a **Use this template** gombra, majd klónozd az új repót.
2. Írd át a tárgy adatait a `data/project.tex` fájlban (`\subject`, `\coursecode`, `\examtitle`).
3. Ha a vizsgához nincs szükség minden PDF-re, töröld a felesleges `main-*.tex` fájlokat (illetve szükség szerint a `content/theory.tex`, `content.tex` vagy `studyplan.tex` megfelelő blokkjait), és jelöld be az aktív kimeneteket az `AGENTS.md` *Active Deliverables* listájában.
4. Tedd a forrásanyagokat (előadás, gyakorlat, mintaZH) a `res/` mappába.
5. Hozd létre a témakörönkénti fájlokat a `content/` mappában, vedd fel őket a `content.tex`-be, és töltsd fel az elméleti modult (`content/theory.tex`).
6. Igazítsd a `studyplan.tex` sorait és `\planexrangetime` szeleteit a témakörökhöz (maradjon pontosan 1 A4-es oldal).
7. Töltsd ki az `AGENTS.md` *3. Course-Specific Setup* részét a tárgy jelöléseivel és módszereivel.

## Fordítás és tisztítás

Az aktív PDF-ek fordítása LuaLaTeX-hel (alapértelmezetten mind a négy):

```bash
latexmk -lualatex main-list.tex main-blank.tex main-solution.tex main-theory.tex
```

Segédfájlok törlése (`*.aux`, `*.log`, `*.toc`, stb.):

```bash
latexmk -c
```

## Mappaszerkezet

```text
.
├── AGENTS.md           # Agent-irányelvek és minőségi ellenőrzési szabályok
├── README.md
├── preamble.tex        # Közös beállítások belépési pontja
├── packages.tex        # Csomagok (babel/magyar, tikz, pgfplots, amsmath, hyperref, ...)
├── conf.tex            # TikZ/pgfplots és tördelési beállítások
├── units.tex           # SI mértékegység makrók
├── macros.tex          # Feladat/megoldás környezetek, időkövetés, blank mód
├── learntime.lua       # Dinamikus tanulásiidő-elemző
├── data.tex            # Projektdatok betöltése
├── data/project.tex    # \subject, \coursecode, \examtitle
├── title.tex           # Címsor + becsült teljes tanulási idő
├── header.tex          # Élőfej és oldalszámozás
├── studyplan.tex       # 1 oldalas vizuális tanulási ütemterv
├── content.tex         # Gyakorlati fejezetek listája
├── content/            # Témakörök (01_*.tex, ...) és theory.tex
├── res/                # Kurzus forrásanyagai (PDF-ek)
└── magyar.ldf          # Magyar babel definíció
```
