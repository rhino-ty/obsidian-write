---
name: obsidian-write
description: >
  Conventions and a post-write check for notes in an Obsidian vault: heading
  depth, horizontal rules, tab indentation, sticker frontmatter for note icons,
  a 5-axis tag model, PARA, and the CommonMark flanking rule that turns **bold**
  into literal asterisks next to Korean / Japanese / Chinese particles
  (`**용어(gloss)**는`). Ships a script that finds bold that will not render.
  Use when writing or editing a .md note inside an Obsidian vault, when asked
  whether bold is broken in a note, when the vault's CLAUDE.md turns on an
  "obsidian-write §6 Optional" policy, or when another Obsidian writing skill
  fires in the vault (they delegate format here via the signal
  `.claude/skills/obsidian-write/SKILL.md`). Triggers: obsidian, vault note,
  emphasis breakage, 옵시디언, 노트 작성, 강조 깨짐, 볼드 깨짐, オブシディアン,
  強調が壊れる, 笔记写作, 强调失效. Not for markdown outside a vault (READMEs,
  code docs, app strings, em dash cleanup there), Logseq / Notion / Bear,
  dataviewjs widgets, the review-note workflow itself, or blog conversion.
metadata:
  author: rhino-ty
  version: "0.3.0"
---

# obsidian-write — Obsidian Vault Writing Convention SSoT

> One authoritative file for the decisions that recur when writing Obsidian notes. Other writing skills delegate format to it through the vault signal `.claude/skills/obsidian-write/SKILL.md`: they own their workflow (interviews, lecture analysis), this file owns the format of the note they produce.

**Not for**: markdown outside a vault, dataviewjs widgets, the review-note workflow itself (polymedia-review-skill delegates here for format only), blog conversion (review-myblog-converter), Logseq / Notion / Bear.

Notes follow the user's language. These rules are written in English, so never translate the user's content into English. Scripts are in `scripts/`, deep-dives in `ref/`, and worked notes in `examples/`, all relative to this skill's directory.

## Core vs Recommended vs Optional

| Tier | Items | Apply when |
|---|---|---|
| **Core** | Heading (§3) · Horizontal rule (§4) · Indentation (§5) · Emphasis-breakage rule (§6) · Self-check (§10) | Always in a vault |
| **Recommended** | Sticker frontmatter (§2) | The vault runs an icon plugin (`make-md` or `iconic` in `.obsidian/community-plugins.json`), or its notes already carry `sticker` |
| **Optional** | Writing style (§1) · 5-axis tags (§7) · PARA (§8) · the §6 Optional policies | The vault's `CLAUDE.md` adopts it, or the existing notes around the target visibly follow it |

Optional items are one user's validated habits, not defaults. Before adding tags, ADR sections or a PARA path to a vault that shows no sign of them, check the vault's `CLAUDE.md` and two or three neighbouring notes. Follow what the vault already does.

---

## 1. Writing Style (Decision Logging)

1. **ADR-style structure** for a non-trivial decision recorded in a note: Context → Decision → Rationale → Consequences. Conclusions decay without their reasoning.
2. **TODO markers**: mark unresolved items with `TODO:` so they grep cleanly.
3. **Preserve deprecated decisions**: use ~~strikethrough~~ rather than deleting, so the historical context survives.
4. **Tables for comparative analysis**: trade-off matrices go in tables, not prose lists.
5. **Leave the owner's inline commentary alone.** Doubts and half-formed reactions in their own voice are part of the note, not noise to tidy away. Do not invent commentary in their voice either.

---

## 2. Frontmatter (Sticker / Folder Icons)

**Note icon**: Don't put emoji in the filename. Put it in frontmatter `sticker`:

```yaml
---
sticker: emoji//{unicode-codepoint(lowercase hex)}   # or: lucide//{icon-name}
---
```

- `sticker: emoji//1f4d6` → 📖, `sticker: emoji//1f9e0` → 🧠
- `sticker: lucide//info` → a [Lucide](https://lucide.dev) icon, the set Obsidian ships
- Multi-codepoint emoji join their codepoints with `-`: `emoji//1f647-200d-2642-fe0f` → 🙇‍♂️

**Why keep `sticker` without Make.md**: the format came from Make.md, but the convention does not depend on it. `sticker` is plain text inside the note, so it survives renames and moves made outside Obsidian (Finder, scripts, git), it survives switching icon plugins, and any tool can read it.

| Icon plugin | How `sticker` reaches the screen |
|---|---|
| **Make.md** | Reads `sticker` natively |
| **Path-keyed plugins** (Iconic, and others that keep icons in their own settings file) | A small script generates the plugin's settings from `sticker`. `sticker` stays the source, the settings file is derived. Details in `ref/obsidian-plugin-essentials.md` §1 |
| None | The field is inert text. Nothing breaks |

**Folder icon**: Don't put emoji in the folder name (sync / cross-platform breakage). Where the folder's icon lives depends on the plugin:

- **Plugins that store folder icons themselves** (Iconic and similar): set it in the plugin's UI. No file is needed. This is the default for new vaults.
- **Make.md**: Make.md keeps a folder's icon in a *folder spec note*, a `.md` with the same name as the folder (`Recipes/Recipes.md`), and writes its own fields into it:

  ```yaml
  ---
  _filters: []
  sticker: emoji//1f48a
  color: ""
  ---
  ```

  `_filters` and `color` belong to Make.md. Don't copy them into notes or templates on any other setup.

**Folder description**: When a folder needs README-style context (what it is *for*, what goes where), write an **overview note** named `{folder} overview.md` in the user's language (`{폴더명} 개요.md` in a Korean vault), and only when there is something to say (a script-generated list of the folder's notes counts: see `ref/para-classification.md`, "Overview as a generated index"). Give every overview note the same distinctive sticker (e.g. `lucide//info`) so the file explorer reads it as "about this folder" rather than a second copy of the folder. Without Make.md, a same-name note (`Recipes/Recipes.md`) sits in the explorer as a duplicate of its folder unless a folder-note plugin hides it, which adds a dependency and no information. See `examples/example-folder-overview-note.md`.

---

## 3. Heading Rules

Obsidian's *Inline Title* renders the filename as h1. Using h1 in the body produces a duplicate title. Therefore:

- Body starts at **h2 (`##`)**
- Body ends at **h4 (`####`)** maximum
- `h1` (`#`) is **forbidden in the body**

Deeper hierarchy: use `**bold labels**` inside the body. Don't create h5 / h6.

**No numbered headers**: `## 1. Topic` ❌ → `## Topic` ✅. Outline view gets cluttered with numbers and reordering breaks them.

> This skill's own files use numbered headers and an h1 because they are read on GitHub, not in a vault. The rules apply to vault notes you write. `examples/*.md` wrap each demo note in a fence, and the demo inside follows every rule.

---

## 4. Horizontal Rule (`---`)

`---` is **only used between h2 sections**. Never between h3s: they're siblings under the same h2 context, separated by blank lines. The frontmatter delimiters are the only other `---`.

---

## 5. Indentation

List sub-items use **tabs**, not spaces. Obsidian's behaviors (toggle, fold, drag) are tab-based:

```markdown
- Top-level item
	- Second level (1 tab)
		- Third level (2 tabs)
```

---

## 6. Emphasis (`**`, `*`, `_`) — CommonMark Flanking Rule

> The **single most important rule** for CJK note authors. Bold/italic markup breaks far more often in CJK text than in Latin text, because particles attach to the word with no space.

### Master Rule (one line)

> **If the character immediately inside `**` is not a letter or digit (of any script: Hangul, Han, Kana, Latin), it's at risk.** Whitespace, line-start, or line-end on the outside saves it.

This is CommonMark 0.31.2 §6.2, which Obsidian follows: a closing `**` preceded by punctuation closes only when whitespace or punctuation follows it, and an opening `**` followed by punctuation opens only when whitespace or punctuation precedes it. "Punctuation" means Unicode P or S category, so `"` `'` `(` `)` `.` `,` `:` `—` `!` `?` `;` `$` `·` `「` `」` `。` `、` and a backtick all count.

### When it breaks

Both conditions must hold on the same delimiter:
1. **Outside** the `**` has a letter or digit attached *without whitespace*
2. **Inside** the `**` (right against the delimiter) has punctuation

**Either delimiter alone is enough to kill the entire bold.** Opening and closing delimiters are judged independently, which is also why punctuation *outside* a letter-ended bold is safe: `**활용**(exploitation)과` and `"**용어**"이다` both render.

### Quick examples (CJK / Korean — the worst case)

```
❌ **활용(exploitation)**과     ← closing ** preceded by `)`, followed by Korean particle `과`
✅ **활용**(exploitation)과     ← keep only the Korean term bold; English gloss outside

❌ 이건**"한 우물 파기"**이다  ← both sides break
✅ 이건 "**한 우물 파기**"이다  ← punctuation outside the bold

❌ **결론적으로,**이렇게       ← closing ** preceded by `,`, followed by `이`
✅ **결론적으로**, 이렇게      ← comma outside

❌ **`useState`**를 쓴다       ← closing ** preceded by a backtick
✅ `useState`를 **쓴다**
```

### Quick examples (English — happens but rarer)

```
❌ word**"text"**here           ← both sides break (no whitespace + punct inside)
✅ word "**text**" here

❌ conclusion**(note)**follows  ← same pattern
✅ conclusion (**note**) follows
```

### Universal fix

Put `**` so that the character immediately inside is a letter. If you need punctuation adjacent to bold, move it outside or extend the bold to include the particle.

### `*`, `_` and `==`

`*` (italic) follows the same rule. `_` and `__` are stricter: they cannot open or close inside a word, so `__용어__는` breaks even with letters inside. Use `*` / `**` in CJK prose. `==highlight==` is an Obsidian extension that behaves the same way in practice. The self-check script covers `**`, `__` and `***`. Check `==` and single `*` by eye against the master rule.

### Optional policies (opt-in per vault)

Three typography policies stack on top of the rule above. Each applies only when the vault's `CLAUDE.md` (or equivalent agent context file) turns it on, and the full text lives in **`ref/optional-policies.md`**: read it when any of these lines is present.

- **Two-tier emphasis hierarchy** — `**bold**` marks what a skimmer should catch, `==highlight==` marks only the must-not-miss lines, and single italic is banned in Korean prose. Activation:

  ```markdown
  ## Emphasis policy
  Two-tier hierarchy ON (obsidian-write §6 Optional). Korean italic banned.
  ```

- **Quantitative highlight budget** — on top of the two-tier hierarchy: at most 3 highlights per h4 leaf, 4 per h3 leaf, 5 per h2 leaf, 1 in a parent heading's lead paragraph. Activation adds:

  ```markdown
  Quantitative highlight budget ON — h4=3 / h3=4 / h2=5, parent-lead=1 (obsidian-write §6 variant).
  ```

- **Korean punctuation policy (em dash ban)** — no `—`, `–`, `;` or ASCII `--` in Korean prose. `·` stays. Split the sentence instead of swapping in another mark, and never bulk-convert an existing vault. Activation:

  ```markdown
  ## Punctuation policy
  Korean em dash ban ON (obsidian-write §6 Optional). En dash and semicolon banned too, `·` kept.
  Retro-conversion OFF. New notes and edited passages only.
  ```

### Deep-dive

`ref/emphasis-breakage-deep-dive.md`: the flanking spec walkthrough, the six breakage patterns with safe rewrites, the risky-character catalog, and myth-busting. `ref/cjk-language-extra-checks.md`: why each CJK language breaks differently, with per-language fixes.

---

## 7. Five-Axis Tag Model

Tags are **horizontal metadata** — orthogonal to folders and links.

- **Folders** — primary classification (1:1)
- **Links / MOC** — explicit intentional connections
- **Tags** — calling notes from a different axis (a *weak* connector, in Luhmann's Zettelkasten sense)

### The five axes (use tags only along these)

| Axis | Examples | Could be a folder? |
|---|---|---|
| **Status** (state / action) | `#review-needed` `#draft` `#evergreen` `#exam-critical` | ❌ varies over time |
| **Type** (note kind) | `#concept` `#literature-note` `#adr` `#guide` `#essay` | ⚠️ strongly horizontal |
| **Domain** (field / subfield) | `#cs` `#database` `#math` `#psychology` | ❌ forbidden if folder already covers |
| **Topic** (primary concept) | `#deep-learning` `#regularization` | ⚠️ prefer wikilink if a `[[X]]` MOC exists |
| **Context** (situational / meta) | `#mobile` `#review-2026q2` | ❌ ephemeral / meta |

### Forbidden

- Tag with the same name as the containing directory (duplicates the classification axis)
- Free-form tags outside the 5 axes (taxonomy decays)

### Naming

- lowercase + kebab-case + singular (`#literature-note` ✅, `#Literature_Notes` ❌)
- Keep native language (`#복습-필요`, `#推荐`), English singular (`#book` ≠ `#books`)
- Pick one writing system per concept: `#deep-learning` ↔ `#딥러닝` — don't mix
- Before inventing a tag, reuse one the vault already has for that axis

### Operating principles

- **2~5 tags per note**. 10+ is tag-explosion noise.
- **A Topic tag accumulating 5+ notes → graduate to a MOC**: create `MOC - {topic}.md`, switch primary navigation to wikilinks, keep the tag only as a search aid.
- **Status tags need an expiry**: `#exam-critical` is time-bound — note expiry in frontmatter (`tag-expires: 2026-06`) or it becomes a ghost tag.
- **Wikilink or tag**: want the concept clustered → a `[[X]]` MOC note and wikilinks. Want fast search only → tag. Both → wikilink primary, tag secondary.

---

## 8. PARA Classification (Optional, separate reference)

For vaults on Tiago Forte's PARA (`1. Projects` / `2. Area` / `3. Resource` / `4. Archives`): folder placement, the optional `{folder} overview.md`, and the medium-first Resource layout (`PARA/3. Resource/{medium}/reviews/{title}.md`) are in `ref/para-classification.md`. Vaults on another system ignore this section. The rest of the skill is layout-agnostic.

---

## 9. Delegation Interface (for skill authors, separate reference)

For authors of other Obsidian writing skills (polymedia-review-skill, lecture-note skills): `ref/delegation-for-skill-authors.md` covers the detection signal, what is and is not delegatable, and the standard flow. Not needed when writing notes.

---

## 10. Post-Write Self-Check (Mandatory)

Run immediately after Write / Edit, **before** reporting completion to the user. Don't wait to be asked.

```bash
bash "<skill dir>/scripts/audit-vault.sh" "<the note you wrote>.md"
```

It takes any mix of files and folders and exits non-zero on a hit. It needs only bash and perl, so it runs on stock macOS. It reports:

| Tag | Meaning | Fix |
|---|---|---|
| `[open]` / `[close]` | That `**` / `__` cannot open / close under the flanking rule, so the bold renders as asterisks. The message names the characters on each side | §6: move the punctuation outside the bold, or extend the bold over the particle |
| `[unpaired]` | Odd number of `**` on the line: a stray marker, or bold spanning a line break | Close it on the same line |
| `[h1]` / `[numbered]` | §3 violation | Demote to `##`, drop the number |
| `[hr]` | A `---` not followed by an h2 | §4: remove it, or it belongs before an h2 |
| `[italic]` | Korean italic, only with `--korean-italic` (two-tier policy ON) | Bold, backticks, or plain |

The emphasis check applies the flanking rule itself (`scripts/emphasis-check.pl`), so the recommended fixes such as `"**용어**"` and `**용어**(gloss)` are not flagged. Treat every hit as real. Frontmatter, fenced code and inline code are skipped.

When an Optional policy is on, also run its checker: `scripts/em-dash-audit.sh <note>` (Korean punctuation) and `scripts/highlight-budget.sh <note>` (highlight budget). How to read their output is in `ref/optional-policies.md`.

**Do not report "done" to the user while any check returns hits.**

---

## 11. Obsidian-Specific Syntax (separate reference)

`ref/obsidian-syntax-reference.md` is the catalog of what Obsidian adds to CommonMark + GFM: wikilinks and block IDs, embeds, the callout types, typed properties, comments (`%%…%%`, not portable), highlight, math, Mermaid, footnotes, and the extended task states. Look syntax up there. `ref/obsidian-plugin-essentials.md` covers which plugins the conventions assume and how Linter overlaps with §10.

## 12. Agent Context Files (separate reference)

When writing a vault's `CLAUDE.md` or `AGENTS.md`, apply §3–§6 and §10, but not sticker, tags or PARA (these files are not classified notes). Numbered headers are fine there. Template and format notes: `ref/agent-context-files.md`.
