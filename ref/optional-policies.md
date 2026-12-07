# Optional Emphasis and Punctuation Policies

> The three opt-in policies of `SKILL.md` §6. A vault turns one on with a line in its root `CLAUDE.md` (or equivalent agent context file) that names "obsidian-write §6 Optional"; the activation lines are below and in `SKILL.md` §6. Read this file when such a line is present. Without one, none of this applies.

## Two-tier emphasis hierarchy

Some vaults adopt a stricter emphasis policy so scanning has reliable visual weight. This is **opt-in** — when active, `**bold**` and `==highlight==` form a 2-tier hierarchy, and Korean prose forgoes italic entirely. The self-check covers the italic ban with `scripts/audit-vault.sh --korean-italic`.

**Hierarchy (when enabled)**

| Tier | Marker | Use | Budget |
|---|---|---|---|
| L0 | plain | normal prose | 80%+ |
| **L1 — scanning** | `**bold**` | important content — not the absolute core, but worth catching on a skim (keywords, one-line conclusions, table cells deserving emphasis) | use as needed — multiple per paragraph is fine when each marks distinct importance; avoid bolding every sentence |
| L2 — crystallization | `==highlight==` | **must-not-miss points** — the lines a reader would actively suffer for skipping | sparingly — no flooding |

L2 is for content the reader cannot afford to miss. "Sparingly" is guidance, not a count — **two in one paragraph is fine** if both are genuine must-not-miss points. The real failure mode is flooding: if **every** paragraph's takeaway is `==highlighted==`, the hierarchy flattens and the marker stops carrying signal. The judgment is qualitative ("would the reader regret missing this?"), not a counter.

**Italic policy**

- ❌ Korean prose — single `*x*` / `_x_` banned. Korean fonts render italic as a slanted glyph that adds visual noise without semantic gain; the 2-tier hierarchy above covers what italic would have signaled.
- ✅ English-only italic still allowed — book titles (`*Thinking, Fast and Slow*`), foreign loanwords (`*ad hoc*`, `*de facto*`), deliberate stress inside English-only sentences.
- Mixed-language sentence with Korean as the matrix language → no italic. Move the English term into bold or backticks instead.

**Boundary cases**

- *Structural bold is exempt from the L1 budget* — `**기출X**:`, `**Q1:**`, `**답: ③**`, table-header bold, callout-internal labels (`> [!TIP] **요점:**`) are pattern markers, not hierarchy emphasis. They don't count toward the L1 budget at all. The budget is for *prose* bold.
- *No nesting between tiers* — `**중요 ==핵심==**` and `==핵심 **강조**==` are both forbidden. The two tiers are mutually exclusive; pick the higher one and drop the inner.
- *Callout titles minimize emphasis* — the callout itself is already visual separation. `> [!IMPORTANT] **중요**` doubles the signal; just `> [!IMPORTANT] 중요` is enough.
- *Highlight inside a quote/blockquote* is fine; it's the rare cross-tier marker that survives.

**Activating this policy in a vault**

Add to vault root `CLAUDE.md` (or equivalent agent context file):

```markdown
## Emphasis policy
Two-tier hierarchy ON (obsidian-write §6 Optional). Korean italic banned.
```

Host skills (knou-note-writer, polymedia-review-skill, etc.) that delegate format authority here automatically inherit the policy.

## Quantitative highlight budget variant

A further opt-in *on top of* the two-tier hierarchy above. The qualitative
"would the reader regret missing this?" rule scales with judgment, but exam-prep
or scan-heavy vaults benefit from a hard count — readers actively skim for
`==highlights==` as the answer-key layer, so flooding kills the signal fast.

When this variant is active:

| Deepest header in branch | Budget per leaf section |
|---|---|
| `#### ` (h4 leaf) | **3 highlights** |
| `### ` (h3 leaf — no h4 below) | **4 highlights** |
| `## ` (h2 leaf — no h3, h4 below) | **5 highlights** |

Rule: base **3** at the deepest level, **+1** per shallower step. A shallower section covers more material, so it earns a small budget increase.

**Parent-header lead paragraphs** — when an h2 or h3 has child headers, its own direct body (the lead paragraph before the first child header) gets a **budget of 1** highlight. Enough for a single banner term, not a full takeaway.

**Counting**

- Each `==occurrence==` costs 1 — repeating the same word twice still costs 2.
- Budget applies per *leaf section* (the deepest header in that branch).
- Callout-internal highlights count toward the parent section's budget.
- Structural emphasis (table headers, `**Q1:**`, `**답:**`) is bold-only — highlights have no structural exemption.
- Front-matter and code fences are not counted.

**Why these numbers**

3 maps to a reader's working-memory chunk for one subsection (a deepest leaf is the smallest navigable unit — usually one concept, one formula, or one pitfall). +1 per shallower step keeps the parent banner usable without inheriting full child budgets. Parent-lead =1 is a banner allowance, not a full takeaway.

**Activation** — replace the two-tier activation line in `CLAUDE.md` with:

```markdown
## Emphasis policy
Two-tier hierarchy ON (obsidian-write §6 Optional). Korean italic banned.
Quantitative highlight budget ON — h4=3 / h3=4 / h2=5, parent-lead=1 (obsidian-write §6 variant).
```

Self-check: `scripts/highlight-budget.sh <note>` reports each section over budget.

## Korean punctuation policy (em dash ban)

A third opt-in, sitting next to the italic ban above for the same reason: both are *typography* decisions about Korean prose, not rendering fixes. When this policy is active, the **em dash (`—`) is banned in Korean prose**, along with the en dash (`–`) and the semicolon (`;`). The `·` (가운뎃점) is explicitly *kept* — it is strongly idiomatic Korean and stays in use for enumeration.

**Why**

Korean orthography does include a dash (줄표, `―`), but modern Korean digital writing barely uses it. The deeper reason is sentence structure. English tolerates long compound sentences, so a dash joining two clauses reads naturally. Korean prefers short sentences, so a dash-joined clause runs long and lands as translationese (번역문투). This is why substituting a different mark is only a half fix, and why the last row of the table below is the one that matters.

**Replacements, in order of naturalness**

| What the dash was doing | Korean replacement |
|---|---|
| Aside after a complete sentence | **Full stop.** Split into two sentences. This is the default |
| Label and value | Colon (`**프리징**: 미니언 3~4마리 유지`) |
| Short parenthetical | Parentheses |
| Cause / consequence | Arrow (`→`) |
| Reason, restatement, contrast | **Conjunctive adverb or connective ending** (왜냐하면 · 즉 · 따라서 · 다만 · 반면) |

Swapping one mark for another mark leaves the awkwardness in place: a colon in the position of a post-sentence aside still reads wrong. End the sentence with a full stop and open the next one with a conjunctive adverb. That is the fix that absorbs the dash into grammar instead of relocating it.

**Scope**

- Korean prose only. English-only sentences, bibliographic entries, and quoted source text keep whatever punctuation the source used. The scope is **per dash, not per line** — a Korean line may hold an English clause, and a dash inside that clause is fine.
- **Filenames are in scope.** A Korean note title is Korean prose too. A dash there is judged on the whole stem, not on the dash's immediate neighbours, because a title is one short unit: `회독 1 — CORE (1·2·3·4강)` is a Korean name even though the dash sits between `1` and `CORE`. A genuinely English name like `Design Notes — English Only` passes.
- **A dash inside a `[[wikilink]]` is a filename reference, not prose.** Rewriting it without renaming the file breaks the link. This is not hypothetical: a bulk conversion that rewrote link text and left filenames alone once broke 387 wikilinks in one vault. Rename the file and update its referrers together, or leave both alone.
- Code fences, inline code, math, and frontmatter are out of scope.
- Metalinguistic mentions are exempt — a line *about* the em dash (like this section's own text) will trip the detector and is an expected hit.
- **ASCII `--` counts as the same violation.** It is the em dash in disguise, and in markdown prose it is not syntax at all — it renders as two literal hyphens. Real `-` runs (horizontal rules, table delimiter rows, CLI flags in code, HTML comments, link targets) are out of scope.

**Retro-conversion warning**

Do not bulk-convert an existing vault by regex. The correct replacement depends on what the dash was doing in that specific sentence, and it varies per occurrence, so a blind substitution produces worse Korean than the dash did. Migrate on touch: apply the policy to new notes and to passages you are already editing, and leave archived notes alone. Filenames containing `—` are a separate and worse case — renaming them breaks every inbound wikilink, so leave them unless you are prepared to fix all referrers.

**Activating this policy in a vault**

Add to vault root `CLAUDE.md` (or equivalent agent context file):

```markdown
## Punctuation policy
Korean em dash ban ON (obsidian-write §6 Optional). En dash and semicolon banned too, `·` kept.
Retro-conversion OFF. New notes and edited passages only.
```

Self-check: `scripts/em-dash-audit.sh <note or folder>`. It judges per dash, not per line, and tags each hit: `[dash]` / `[ascii]` / `[both]` and `[fname]` are real violations. `[link]` is a dash inside a `[[wikilink]]`, a filename reference: never fix it on its own (see Scope above). Expected false positives: metalinguistic lines (prose about the dash) and quoted or bibliographic source text. Fix with the full stop or a conjunctive adverb from the table above, not another mark. Flags: `--no-ascii` · `--no-links` · `--no-fname` · `--only-fname` · `-c`.
