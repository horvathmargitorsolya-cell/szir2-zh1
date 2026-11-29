# AGENTS.md — LaTeX Exam Study Guide

## 1. Hard Rules (NEVER VIOLATE)

1. **Compile LaTeX with LuaLaTeX and visually verify every active PDF.**
   - Compile all active entry files configured under **Active Deliverables** in Section 3 (by default `main-list.tex`, `main-blank.tex`, `main-solution.tex`, and `main-theory.tex`) via `latexmk -lualatex <file>.tex` (or run `lualatex` twice so the TOC updates cleanly).
   - Check the `.log` files for any LaTeX errors as well as `Overfull \hbox` / `Overfull \vbox` warnings.
   - **Visually inspect** the generated PDFs (using `read_file` on the PDFs or rendered PNGs) for margin or equation overflows, TikZ block-diagram overlaps/clipping, broken formatting, and awkward page breaks; fix any layout issues found.
   - Respect TeX pitfall constraints:
     - No raw `"` in TikZ due to `magyar.ldf` (the `babel` TikZ library helps, but avoid active quotes inside TikZ options/labels).
     - No `#` inside `solution` environments (`+b` macro parameter grabbing).
     - No floating `figure` / `table` environments inside `subex` or `solution` (use inline TikZ or `tabularx`/`tabular`).
     - Do **not** load `arydshln`; use standard `|` and `\hline` in `array` for partitioned matrices.
2. **Verify ALL math independently with Python before writing `.tex`.**
   - Put any temporary verification scripts in the agent's scratch directory outside the repo — **never** commit temporary scripts or TeX auxiliary/log files (`*.aux`, `*.log`, `*.toc`, `*.out`, `*.fls`, `*.fdb_latexmk`) to the repository.
   - **Never trust scanned student or handwritten solutions blindly.** Always recompute every step independently and document any errors found in `res/` under Section 3 below.

---

## 2. Project Architecture & Deliverables

This repository can compile **up to four modular PDFs** from a single shared LaTeX source (Hungarian, LuaLaTeX target); any target not needed for a given exam may be omitted:

| Entry file | Target PDF | Flag / Mode | Purpose |
|---|---|---|---|
| `main-list.tex` | `main-list.pdf` | `\showsolutionsfalse` | Compact exam-style exercise sheet (`Feladatgyűjtemény`), grouped by solution method. No hints that spoil tricks. |
| `main-blank.tex` | `main-blank.pdf` | `\showsolutionsfalse`, `\blankworksheettrue` | One exercise per A4 page on a 5 mm squared grid (`kockás` lap) with a top-right completion circle; no title/TOC/studyplan/headers/time badges, with a two-level PDF outline (`UseOutlines`: bold numbered topics → exercises). |
| `main-solution.tex` | `main-solution.pdf` | `\showsolutionstrue` | Same exercises with concise exam-ready math/calc solutions rendered inline in blue (`solcolor`) directly under each sub-question. |
| `main-theory.tex` | `main-theory.pdf` | `\showsolutionstrue` | Lecture theory formulated as exam-style questions with diagrams, derivations, and a compact formula/method summary. |

### Shared Files
- `data/project.tex` — course variables: `\subject`, `\coursecode`, `\examtitle`.
- `preamble.tex` — shared setup included by all four entry files (`packages`, `conf`, `units`, `data`, `macros`, `title`, `header`).
- `packages.tex` — core packages (`magyar.ldf` babel, `geometry`, `tikz`, `pgfplots`, `amsmath`, `amssymb`, `mathtools`, `siunitx`, `booktabs`, `enumitem`, `xcolor`, `hyperref`, `bookmark`).
- `conf.tex` — TikZ libraries (including `babel`), `pgfplots` compat `1.18`, `\allowdisplaybreaks`, compact spacing.
- `macros.tex` — `\mat`, `\vect`, `\detm`, `\rankm`, `\adjm`, `\RePart`, `\ImPart`, `\step`, `\ifblankworksheet` worksheet mode (including deferred blank-mode topic & exercise bookmarks via `\blankemitbookmarks`), `sectionnote` environment (suppressed in `main-blank.pdf`), `exercise` counter/environment (optional `[<minutes>]` learning-time arg, hidden in `main-blank.pdf`), dynamic `.aux` time helpers, Lua time helpers via `learntime.lua`, `subex` list (`a.`, `b.`, `c.`), and `+b`-grabbing `solution` environment.
- `learntime.lua` — Lua helper loaded by `macros.tex` that parses `\section`, `\begin{exercise}[<minutes>]`, and `\addlearntime{<minutes>}` directly from `content/*.tex` (via `content.tex`) and `content/theory.tex` so `studyplan.tex` displays live combined Practice + Theory totals with zero cross-`.aux` compile-order dependency.
- `title.tex` / `header.tex` — title block (with live `\totallearntimetext`) and running headers using `\subject`, `\coursecode`, and `\examtitle`.
- `studyplan.tex` — single-page visual study plan (`Tanulási ütemterv (1 hét ± 2 nap)`) included in `main-list.tex`, `main-solution.tex`, and `main-theory.tex`.
- `content.tex` — `\input`s all practice section files under `content/`.
- `content/theory.tex` — theory questions, derivations, and summary for `main-theory.tex`.

### Flexible Deliverables (Omitting Unused PDF Types)
Not every exam needs all four PDFs (e.g., pure calculation exams, pure theory/oral exams, or MCQ/essay/coding exams). Remove unneeded targets cleanly as follows and keep `studyplan.tex` and Section 3 in sync:
- **Calculation-only exam (no `main-theory.pdf`)**: delete `main-theory.tex` and `content/theory.tex`; remove the `Elmélet` block and the `(\planpractotaltext{} + \plantheototaltext)` split breakdown from `studyplan.tex`; update the schedule rows and bottom tip (`learntime.lua` returns `0` gracefully when `content/theory.tex` is absent).
- **Theory-only exam (no practice sheets)**: delete `main-list.tex`, `main-blank.tex`, `main-solution.tex`, `content.tex`, and practice `content/01_*.tex` files (or optionally keep a `\showsolutionsfalse` self-test variant of `main-theory.tex`); remove the `Gyakorlat` block and split breakdown from `studyplan.tex`; update the schedule rows and bottom tip (`learntime.lua` returns `0` gracefully when `content.tex` is absent).
- **No squared worksheet (`main-blank.pdf` unneeded)**: delete `main-blank.tex` and remove `blank` references from `studyplan.tex`.
- **No compact list (`main-list.pdf` unneeded)**: delete `main-list.tex` and remove `list` references from `studyplan.tex`.
- **No study plan (`studyplan.tex` unneeded)**: remove `\input{studyplan}` and the following `\newpage` from active `main-*.tex` files and delete `studyplan.tex`.
- **Update Section 3**: always record which targets are active under **Active Deliverables** below so future agents only compile and maintain those targets and never recreate dropped files.

---

## 3. Course-Specific Setup

- **Active Deliverables**:
  - `[ ]` `main-list.pdf` (`main-list.tex`) — *removed (theory-only course)*
  - `[ ]` `main-blank.pdf` (`main-blank.tex`) — *removed (theory-only course)*
  - `[ ]` `main-solution.pdf` (`main-solution.tex`) — *removed (theory-only course)*
  - `[x]` `main-theory.pdf` (`main-theory.tex`) — full theory study guide (`\showsolutionstrue`)
  - `[x]` `main-theory-blank.pdf` (`main-theory-blank.tex`) — self-test question sheet (`\showsolutionsfalse`)
  - `[x]` `studyplan.tex` — 1-page theory-only study plan included in both `main-theory.tex` and `main-theory-blank.tex`
  - `[x]` `flashcards/index.html` — interactive offline HTML flashcard deck (atomic breakdown of `1.1`–`7.6` + Section 8 pairs & glossary)
- **Course metadata** (`data/project.tex`):
  - `\subject`: `Szakellátási Informatikai Rendszerek II.`
  - `\coursecode`: *(empty — omitted cleanly in `title.tex`)*
  - `\examtitle`: `1. ZH felkészítő`
- **Theory Section Map** (`content/theory.tex` → `content/t01_*.tex` .. `content/t08_*.tex`):
  - `t01_kir_alapok.tex`: A KIR fogalma, felépítése és a fejlesztési életciklus (1. ea. + dokumentumhierarchia)
  - `t02_uzleti_problemak_igenyek.tex`: Üzleti problémák, igények feltárása és üzleti megalapozás (2. ea.)
  - `t03_uzleti_igenyspecifikacio.tex`: Az üzleti igényspecifikáció (ÜIS) (3. ea. + 1. ea. szerkezet)
  - `t04_kir_kovetelmenyek.tex`: Kórházi Információs Rendszerek követelményei (4. ea.)
  - `t05_kovetelmenyspecifikacio.tex`: A követelményspecifikáció (KS) (5. ea. + 1. ea. szerkezet)
  - `t06_funkcionalis_specifikacio.tex`: A funkcionális specifikáció (FS) (6. ea. + 1. ea. szerkezet)
  - `t07_megrendelestol_bevezetesig.tex`: Megrendeléstől a bevezetésig: megvalósítás, tesztelés és élesindulás (7. ea.)
  - `t08_osszefoglalo_fogalomtar.tex`: Összefoglaló táblázatok, 20–30 perces szóbeli vázlat és fogalomtár (`\addlearntime{25}`)
- **Notation & Method Conventions**:
  - **Language & Terminology**: Hungarian-first phrasing with standard abbreviations explained in full on first/key use (`KIR`, `ÜIS`, `KS`, `FS`, `AS-IS`, `TO-BE`, `BPMN 2.0`, `CRUD`, `RBAC`, `SSO`, `MPI`, `ADT`, `EHR`, `PACS`, `HIS`, `MoSCoW`, `V&V`, `UAT`, `TTT`, `SLA`, `TCO`, `KPI`).
  - **Answer Style**: Short-answer exam questions paired with structured, clear Hungarian explanations (bullet points, bold key terms, concrete KIR examples such as *elektronikus vizsgálatkérés*, *PACS-képelérés*, *szakrendelési előjegyzés*, and explicit cross-phase connections) so the student can answer ZH1 short-answer questions AND speak fluently for 20–30 minutes.
  - **TeX Constraints**: No raw `"` in TikZ; no `#` inside `solution`; no floating `figure`/`table` inside `exercise`/`solution` (use inline `tikzpicture` or `tabularx`). Compiled `main-*.pdf` files are `.gitignore`d; `.tex` sources and `res/*.pdf` are tracked.
- **Known Errata & Deduplication in `res/`**:
  - `SZIR_II_2026_5_ea.pdf` p. 2: Agenda slide copy-pasted from Lecture 4 (*Kórházi Informatikai Rendszerek követelményei*).
  - `SZIR_II_2026_6_ea.pdf`: duplicate slides on p. 11 & p. 14 (*A hatókör határai*), duplicate slides on p. 16 & p. 17 (*3. Adatmezők és adatszótár*), and typo on p. 43 (*Összefoglalál*).
  - `SZIR_II_2026_7_ea.pdf` p. 3: slide title says *A követelményspecifikáció helye a fejlesztési folyamatban* instead of megvalósítás/bevezetés.
  - **Deduplicated cross-lecture overlaps**: 3-level specification hierarchy & roles (1/3/5/6), problem/need/stakeholders/AS-IS/TO-BE/risks (2/3), CRUD/PACS/logging examples (4/5). All merged sources are cited in `% Forrás:` comments.

---

## 4. Workflow for Adding Materials from `res/`

When source PDFs (practice sheets, lectures, past exams, formula sheets) are placed under `res/`:

1. **Read all pages visually** using `read_file` (scanned handouts often have weak or empty OCR).
2. **Inventory & deduplicate (by source AND by solution method)**:
   - Check existing `% Forrás: ...` comments in `content/*.tex` and `content/theory.tex` so identical exercises from overlapping handouts are not added twice.
   - **Deduplicate by mathematical structure & solution method, not just wording**: if an exercise uses the exact same governing equations and solution steps as another (e.g., parameter variants such as `„a”/„3” változat` or `felső/alsó`, flipped direction with identical math, or a different physical story around the same equation chain), **do not keep it as a separate exercise**. Keep one representative exercise (the richest/cleanest variant), list all merged sources in `% Forrás:`, and—only if a variant introduces a genuinely distinct edge case, trap, or sign flip—fold it in as a compact sub-question (`\item`) rather than a standalone exercise.
3. **Classify by solution method**:
   - Calculation/design problems → matching method section in `content/01_*.tex`–`content/NN_*.tex`.
   - Pure theory, diagram explanations, derivations, conceptual short-answer questions → `content/theory.tex`.
   - Add complementary synthetic trick exercises if important exam variations are missing.
4. **Verify all numbers in Python** before editing `.tex`.
5. **Update learning-time estimates & `studyplan.tex`**:
   - Tag every `\begin{exercise}[<minutes>]` with a realistic numeric estimate; use `\addlearntime{<min>}` for non-exercise theory/formula sections.
   - Update section rows, `\plansectime{...}`, and `\planexrangetime{prac|theo}{<sec>}{<from>}{<to>}` slice bounds in `studyplan.tex` whenever sections or exercises are added or reordered (totals and daily averages update automatically via `learntime.lua`).
   - Keep `studyplan.tex` concise, visual, and strictly **1 single A4 page** with zero overflows.
6. **Compile and visually verify** all active PDFs listed under **Active Deliverables** in Section 3.

---

## 5. Style Rules

### Exercise Style (`main-list.pdf` / `main-blank.pdf`)
- Preceded by `% Forrás: <filename> / <exercise>` comment.
- Wrapped in `\begin{exercise}[<minutes>] ... \end{exercise}` where the optional argument is strictly a numeric learning-time estimate in minutes — **never** a method hint that spoils tricks.
- Formal Hungarian phrasing (`Adott az alábbi...`, `Írja fel...`, `Határozza meg...`, `Számítását ellenőrizze...`).
- Sub-questions use `\begin{subex} \item ... \end{subex}` (`a.`, `b.`, `c.`).
- Put `\begin{solution} ... \end{solution}` **inline directly inside each `\item`** (or directly after the exercise body if there are no sub-questions), so `main-solution.pdf` shows each solution immediately beneath its sub-question.

### Solution Style (`main-solution.pdf`)
- **Only what to write on the exam**: concise equations, intermediate steps, minimal 1–3 word Hungarian labels (`invertálható`, `kar. pol.`, `ellenőrzés`). No textbook prose.
- Use shared macros consistently: `\mat{A}`, `\vect{x}`, `\detm{...}`, `\rankm{...}`, `\step{1}`, etc.
- Hungarian decimal comma in math: `{,}` (e.g. `0{,}5`, `9{,}48\%`).
- Box final results with `\boxed{...}`.
