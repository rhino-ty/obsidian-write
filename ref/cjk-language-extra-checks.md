# CJK Language Extra Checks

> Why Korean, Japanese and Chinese break `**bold**` more often than Latin text, and the per-language fixes. Referenced from `SKILL.md` §6. Detection needs no CJK-specific step: `scripts/audit-vault.sh` applies the flanking rule itself, so it covers every script the same way.

## 1. Why CJK is different

In **Latin** text, words are separated by spaces. Punctuation usually sits at the end of a word, with whitespace before the next word. This naturally satisfies CommonMark's flanking rule — `**bold**.` works because the closing `**` has a letter inside and `.` outside, then whitespace before the next word.

In **CJK** text:

| Language | Particles / joiners attached without whitespace |
|---|---|
| **Korean** (한국어) | 조사 (postpositional particles): 이/가/은/는/을/를/의/와/과/에/에서/으로/이다/이며/이고/하고/입니다 |
| **Japanese** (日本語) | 助詞 (particles): は/が/を/に/で/と/の/から/まで/より/って/だ/です |
| **Chinese** (中文) | 虚词 (function words): 的/了/着/过/也/都/还/就/才 (less attached than Korean/Japanese but still appears) |

These attach to whatever precedes them with **no whitespace**. When the preceding token ends with `**`, the closing delimiter sees a word character outside and (often) punctuation inside — which is exactly the breakage condition.

### Korean is the hardest case

Korean particles are mandatory and morphologically attached. Every noun in running prose has a particle. So `**term**`-then-particle is the *default* sentence structure:

```
**개념**이 (the concept is...)         ← 이 attaches
**기술**을 (the technology, accusative) ← 을 attaches
**방법**으로 (by means of...)          ← 으로 attaches
**결정**의 (of the decision)           ← 의 attaches
```

These are *safe* as written (letter inside `**`, particle outside). But the moment punctuation enters:

```
❌ **결정(decision)**으로
❌ **방법은,**즉
❌ **개념"강조"**이며
```

→ closing delimiter breaks.

### Japanese is similarly fragile

Japanese particles attach like Korean's, with similar fragility:

```
✅ **概念**は (the concept is)
✅ **技術**を (the technology, accusative)
❌ **概念(concept)**は    ← `)` inside + `は` outside → breaks
❌ **方法。**つまり       ← `。` (Japanese period) inside + `つ` outside → breaks
```

Also note: **Japanese punctuation** (`。`, `、`, `」`, `』`) are Unicode punctuation, so they trigger flanking failures identically to ASCII `.`, `,`.

### Chinese is the gentlest CJK case

Chinese has fewer mandatory particles (no postpositional inflection), and many sentences flow without attached function words. But it still hits breakage in technical writing:

```
❌ **概念(concept)**的实现       ← `)` inside + `的` outside → breaks
❌ **方法。**因此                 ← `。` inside + `因` outside → breaks
✅ **概念**(concept)的实现       ← fix
✅ **方法**。因此                ← fix
```

The mitigation: Chinese authors hit breakage less *frequently*, but the cases are identical when they do happen.

---

## 2. Common CJK breakage scenarios → fixes

### Korean — academic gloss + particle (highest frequency)

```
❌ **활용(exploitation)**과 탐사(exploration)
✅ **활용**(exploitation)과 탐사(exploration)

❌ **강화학습(RL)**에서 가장 중요한
✅ **강화학습**(RL)에서 가장 중요한
```

### Korean — quoted concept + particle

```
❌ 이건 **"한 우물 파기"**이다
✅ 이건 "**한 우물 파기**"이다

❌ - **"핵심 개념"**이란
✅ - "**핵심 개념**"이란
```

### Korean — math in academic note + particle

```
❌ **데이터 $D$**에 적용
✅ **데이터** $D$**에 적용**    ← split into two bolds (intentional emphasis)
✅ **데이터 $D$에 적용**         ← extend bold over the particle
```

### Japanese — particle + comment punctuation

```
❌ **概念。**つまり次のような
✅ **概念**。つまり次のような

❌ **手法(method)**は
✅ **手法**(method)は
```

### Chinese — title + function word

```
❌ **概念。**因此我们需要
✅ **概念**。因此我们需要

❌ **方法(method)**的实现
✅ **方法**(method)的实现
```

### Mixed CJK + Latin — code reference + particle

```
✅ **`useState` hook**을           ← closing ** has `k` inside: safe
❌ **`useState`**을                ← closing ** has a backtick inside + particle outside → breaks
✅ `useState`**훅**의              ← looks risky, renders: both ** have a letter inside
✅ `useState`를 **사용해서**        ← reorganize so bold doesn't hug the backtick
```

---

## 3. Editing existing CJK vault — bulk audit

To find existing breakage across a whole CJK vault:

```bash
scripts/audit-vault.sh -q /path/to/vault     # counts only
scripts/audit-vault.sh /path/to/vault        # every hit with its line
```

Expect a CJK-heavy vault accumulated over years to have **hundreds of hits**. Don't try to fix all at once — prioritize:

1. Active study/work notes (PARA Projects + Areas)
2. Recently edited notes (`find . -name '*.md' -mtime -30`)
3. Notes that ranked high in search/MOC traffic
4. Everything else (Resource, Archives) — fix on touch, not in bulk

---

## 4. Editor settings that help

While this skill is convention-as-prompt (not a linter), these editor setups reduce the rate of breakage at type-time:

- **Obsidian Linter plugin** — enable "Move emphasis around punctuation" rules. Won't catch everything (CJK particle awareness is limited) but catches Latin patterns reliably.
- **Markdownlint extension (VS Code)** with the "no-emphasis-as-heading" rule
- **Prettier-markdown** — non-Obsidian but useful for export pipelines

None of these replace writing to the SKILL.md §6 rule and running the §10 check. They're at-type-time safety nets.

---

## 5. Korean punctuation: the em dash problem

Everything above is about markup *breaking*. This section is about markup that renders fine and still reads wrong. It backs the Korean punctuation policy in `ref/optional-policies.md` (`SKILL.md` §6 Optional) and applies only when that policy is active.

### Why the em dash reads as translationese in Korean

Korean orthography does have a dash. 줄표 (`―`, U+2015) is in the 한글 맞춤법 punctuation table, used for insertions and for marking a change of subject. So the objection is not "Korean has no dash." It is that modern Korean digital writing almost never reaches for it, and there is a structural reason.

| | English | Korean |
|---|---|---|
| Preferred sentence length | Long compound sentences are idiomatic | Short sentences are idiomatic |
| Clause joining | Punctuation does it (`—`, `;`, `:`) | Morphology does it (connective endings: `~는데`, `~어서`, `~지만`) |
| Where the logical connector lives | Between clauses, as a mark | Inside the verb, as an ending, or at the head of the next sentence as an adverb |

English hands clause-joining to punctuation, so a dash is doing real syntactic work. Korean hands it to morphology: the connective ending already encodes reason, contrast, or concession. A dash on top of that is redundant machinery, and because dash-joined clauses run long, the result reads like a translated sentence rather than a written one.

The same argument kills two neighbors:

- **En dash (`–`)** — same visual, same problem, plus most Korean readers cannot distinguish it from `—` or a hyphen at body text size.
- **Semicolon (`;`)** — effectively absent from Korean punctuation practice. Where English uses `;` to join independent clauses, Korean uses a full stop plus a conjunctive adverb.

And it spares one:

- **가운뎃점 (`·`)** — strongly idiomatic. It is the standard Korean mark for enumerating tight coordinate items (`읽기·쓰기·말하기`). Keep using it. It is not a dash substitute and should not be pressed into that role.

### The half-fix trap

The most common failed migration is mark-for-mark substitution:

```
❌ 캐시는 빠르다 — 대신 정합성을 잃는다     (dash)
❌ 캐시는 빠르다: 대신 정합성을 잃는다      (colon — still awkward, this is not a label)
❌ 캐시는 빠르다 (대신 정합성을 잃는다)     (parens — demotes a coordinate clause to an aside)
✅ 캐시는 빠르다. 대신 정합성을 잃는다.      (full stop + conjunctive adverb)
```

A colon is correct only when the left side is a *label*, not a sentence. Parentheses are correct only when the right side is genuinely subordinate. When both sides are coordinate clauses, the answer is two sentences.

### Function-to-grammar map

Diagnose what the dash was doing before replacing it:

| Dash function | Korean grammar that absorbs it |
|---|---|
| Reason | `왜냐하면 … 때문이다` · `~라서` · `~기 때문에` |
| Restatement | `즉` · `다시 말해` · `결국` |
| Consequence | `그래서` · `따라서` · `→` |
| Caveat | `다만` · `단` · `~는데` |
| Contrast | `반면` · `오히려` · `~지만` |
| Label and value | `:` |
| Enumeration | `·` |

### Detecting it

```bash
scripts/em-dash-audit.sh note.md              # one note
scripts/em-dash-audit.sh -c /path/to/vault    # whole tree, per-file counts
```

Not awk: BSD awk (macOS) matches `[가-힣]` byte-wise, so it also matches the bytes of `—`, `→` and `·`, and every such line tests as Korean.

Two false-positive classes are expected and should be left alone: **metalinguistic lines** (prose about the dash, including this document) and **quoted or bibliographic source text**, which preserves the source's punctuation.

### Migrating an existing vault

Don't. Not in bulk, anyway. The replacement is function-dependent, so a regex cannot pick it, and a blind `— ` → `. ` substitution produces sentence fragments and orphaned conjunctions at a rate high enough to make the corpus worse than it started. The workable strategy is **migrate on touch**: the policy applies to new notes and to passages you are already editing for other reasons, and archived notes keep their dashes. Filenames are a stricter no — a filename containing `—` is referenced by every inbound `[[wikilink]]`, and renaming it breaks all of them silently.

---

## 6. Acknowledgments

The CJK fragility was originally documented by Korean Obsidian users on the Korean Markdown Forum and consolidated into the rule set this skill packages. Patterns 4–6 (list items, math, mixed scripts) emerged from actual Korean academic note corpora.
