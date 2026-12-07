# example-fix-before-after.md

> A worked example of finding and fixing emphasis-breakage in an existing vault note. Walks through the full loop: open broken note → run the `SKILL.md §10` check → interpret hits → apply `SKILL.md §6` safe-rewrite patterns → re-run to confirm. This is the most common usage pattern after Day 1 of adopting this skill.

---

## Scenario

You've been writing Korean academic notes for a year. You install this skill, run `scripts/audit-vault.sh` over the vault, and one note comes back with the most hits:

```
PARA/2. Area/computer-security/8강. 인증 및 접근통제.md
```

The note opens, looks plausibly fine in Live Preview, but in Reading View several bold spans render as literal `**asterisks**`. The audit reports 6 breakage instances on 5 lines. This walkthrough fixes them.

---

## The broken note (excerpt — before)

````markdown
---
sticker: emoji//1f510
created: 2025-11-12
reviewed: []
tags:
  - cs
  - security
  - concept
---

> **선행 강의**: 7강 (대칭키 암호). **이어지는 강의**: 9강 (보안 프로토콜).

## 인증의 3요소

인증(authentication)은 **사용자가 주장하는 신원이 진짜인지 검증**하는 절차다. 이를 위한 근거는 전통적으로 세 가지로 분류된다.

| 요소 | 영문명 | 예시 |
|---|---|---|
| 지식 기반 | something you know | 비밀번호, PIN |
| 소유 기반 | something you have | OTP 토큰, 스마트카드 |
| 생체 기반 | something you are | 지문, 홍채, 얼굴 |

각 요소가 **단독으로 사용되면(single-factor)**보안이 약하다. 두 요소 이상을 결합하면 **다중요소 인증(MFA, Multi-Factor Authentication)**이라고 한다.

## 접근통제 모델 — DAC vs MAC vs RBAC

세 가지 모델은 **누가 권한을 결정하는가**라는 질문에서 갈린다.

### DAC (임의적 접근통제)

- **자원 소유자(owner)**가 권한을 부여
- 유연하지만, 권한 위임 추적이 어려움
- 예: Unix 파일 시스템의 `chmod`

### MAC (강제적 접근통제)

- **시스템(security policy)**이 권한을 강제
- 사용자가 권한을 임의로 바꿀 수 없음
- 예: SELinux의 라벨 기반 정책

### RBAC (역할 기반 접근통제)

- **역할(role)**을 매개로 권한을 부여
- 사용자 → 역할 → 권한 매핑
- 대규모 조직에서 가장 흔함

## 비교

| 모델 | 권한 결정자 | 유연성 | 일관성 |
|---|---|---|---|
| **DAC**(임의적) | 자원 소유자 | 높음 | 낮음 |
| **MAC**(강제적) | 시스템 | 낮음 | 높음 |
| **RBAC**(역할 기반) | 관리자 | 중간 | 높음 |

## 자기 점검 질문

1. **MFA(Multi-Factor Authentication)**가 단일 요소보다 강한 이유는?
2. **DAC**과 **MAC**의 가장 큰 차이는 무엇인가?
3. **RBAC**에서 사용자 ↔ 권한 사이에 역할을 두는 이유는?
````

---

## Run the check

```bash
scripts/audit-vault.sh "PARA/2. Area/computer-security/8강. 인증 및 접근통제.md"
```

Output (file path shortened):

```
── emphasis breakage ──
8강.md:23: [close] ** between ")" and "보" cannot close bold :: 각 요소가 **단독으로 사용되면(single-factor)**보안이 …
8강.md:23: [close] ** between ")" and "이" cannot close bold :: … **다중요소 인증(MFA, Multi-Factor Authentication)**이라고 한다.
8강.md:31: [close] ** between ")" and "가" cannot close bold :: - **자원 소유자(owner)**가 권한을 부여
8강.md:37: [close] ** between ")" and "이" cannot close bold :: - **시스템(security policy)**이 권한을 강제
8강.md:43: [close] ** between ")" and "을" cannot close bold :: - **역할(role)**을 매개로 권한을 부여
8강.md:57: [close] ** between ")" and "가" cannot close bold :: 1. **MFA(Multi-Factor Authentication)**가 단일 요소보다 강한 이유는?
```

6 hits on 5 lines, all the same pattern: a bold ending in `)` with a Korean particle right after it.

Not reported: the comparison table rows `| **DAC**(임의적) | …`. They look similar but render fine, because the closing `**` has the letter `C` inside. Punctuation *outside* a letter-ended bold is safe, which is the whole point of the §6 rewrite. An older regex-based check flagged these rows; the flanking-rule check does not.

---

## Diagnose each hit

### Line 23 — two breaks in one line

```
각 요소가 **단독으로 사용되면(single-factor)**보안이 약하다. 두 요소 이상을 결합하면 **다중요소 인증(MFA, Multi-Factor Authentication)**이라고 한다.
```

Pattern 1 from `ref/emphasis-breakage-deep-dive.md` §3: Korean academic gloss + particle. Both bolds end with `)` and are followed by a Korean particle (`보안`, `이라고`).

**Fix** (Recipe A, deep-dive §5): pull the gloss outside the bold.

```
각 요소가 **단독으로 사용되면**(single-factor) 보안이 약하다. 두 요소 이상을 결합하면 **다중요소 인증**(MFA, Multi-Factor Authentication)이라고 한다.
```

### Lines 31, 37, 43 — list items

```
- **자원 소유자(owner)**가 권한을 부여
- **시스템(security policy)**이 권한을 강제
- **역할(role)**을 매개로 권한을 부여
```

The same pattern inside list items. The `- ` bullet gives the opening `**` whitespace, but the closing side still breaks.

**Fix**: gloss outside, as in the after note: `- **자원 소유자**(owner)가 권한을 부여`.

### Line 57 — self-check question

```
1. **MFA(Multi-Factor Authentication)**가 단일 요소보다 강한 이유는?
```

Pattern 4 (list item, closing side). Closing `**` against `)` + Korean particle `가`.

**Fix**: pull the gloss outside the bold.

```
1. **MFA**(Multi-Factor Authentication)가 단일 요소보다 강한 이유는?
```

---

## The fixed note (excerpt — after)

````markdown
---
sticker: emoji//1f510
created: 2025-11-12
reviewed:
  - 2026-06-05      # newly added — note revisited & fixed today
tags:
  - cs
  - security
  - concept
---

> **선행 강의**: 7강 (대칭키 암호). **이어지는 강의**: 9강 (보안 프로토콜).

## 인증의 3요소

인증(authentication)은 **사용자가 주장하는 신원이 진짜인지 검증**하는 절차다. 이를 위한 근거는 전통적으로 세 가지로 분류된다.

| 요소 | 영문명 | 예시 |
|---|---|---|
| 지식 기반 | something you know | 비밀번호, PIN |
| 소유 기반 | something you have | OTP 토큰, 스마트카드 |
| 생체 기반 | something you are | 지문, 홍채, 얼굴 |

각 요소가 **단독으로 사용되면**(single-factor) 보안이 약하다. 두 요소 이상을 결합하면 **다중요소 인증**(MFA, Multi-Factor Authentication)이라고 한다.

## 접근통제 모델 — DAC vs MAC vs RBAC

세 가지 모델은 **누가 권한을 결정하는가**라는 질문에서 갈린다.

### DAC (임의적 접근통제)

- **자원 소유자**(owner)가 권한을 부여
- 유연하지만, 권한 위임 추적이 어려움
- 예: Unix 파일 시스템의 `chmod`

### MAC (강제적 접근통제)

- **시스템**(security policy)이 권한을 강제
- 사용자가 권한을 임의로 바꿀 수 없음
- 예: SELinux의 라벨 기반 정책

### RBAC (역할 기반 접근통제)

- **역할**(role)을 매개로 권한을 부여
- 사용자 → 역할 → 권한 매핑
- 대규모 조직에서 가장 흔함

## 비교

| 모델 | 권한 결정자 | 유연성 | 일관성 |
|---|---|---|---|
| **DAC**(임의적) | 자원 소유자 | 높음 | 낮음 |
| **MAC**(강제적) | 시스템 | 낮음 | 높음 |
| **RBAC**(역할 기반) | 관리자 | 중간 | 높음 |

## 자기 점검 질문

1. **MFA**(Multi-Factor Authentication)가 단일 요소보다 강한 이유는?
2. **DAC**과 **MAC**의 가장 큰 차이는 무엇인가?
3. **RBAC**에서 사용자 ↔ 권한 사이에 역할을 두는 이유는?
````

---

## Re-run to confirm

```bash
scripts/audit-vault.sh "PARA/2. Area/computer-security/8강. 인증 및 접근통제.md"
```

Output: `Total hits: 0`, exit code 0.

---

## Lessons from this exercise

1. **Korean academic notes with English glosses are the highest-frequency breakage source.** If your vault has lecture notes with `**한국어 용어(English Gloss)**Korean particle` patterns, expect double-digit hits on first audit.

2. **The fix is mechanical.** All six breaks used `Recipe A` (move the gloss outside the bold). Once you've internalized this, you can edit at type-time without referring back.

3. **Look-alikes are not breaks.** `**DAC**(임의적)` has the same characters as the broken lines in a different order. Which side of the `**` the punctuation sits on is what matters.

4. **Updating `reviewed:` frontmatter at fix-time is a useful habit.** The fixed note now has a record that 2026-06-05 was when it was last revisited, supporting any spaced-repetition workflow.

5. **The fix is also a chance to re-tag.** While in the file, check if any obsolete tags should drop or new ones added. Don't make this a separate pass.

---

## Conventions applied (to this example itself)

- §3 *Heading* — h2 sections (Scenario, Before, Run the check, Diagnose, After, Re-run, Lessons, Conventions), h3 for individual hit diagnoses
- §6 *Emphasis* — every `**bold**` in the demonstration code is intentional; the broken examples are flagged as ❌ explicitly so the self-check would flag them if they were outside a code fence — they're teaching code, not real prose
- §11 *Cross-links* — none; this is a standalone demo

`scripts/audit-vault.sh` skips fenced code, so it reports nothing on this file itself: the broken note above lives inside a fence. Extract it to a `.md` file to reproduce the output shown.

---

## Minimal template to start from

This example is workflow-shaped, not note-shaped, so the "template" is really a checklist:

```
1. Identify candidate note (vault audit, or someone reported breakage)
2. Run scripts/audit-vault.sh on the file
3. For each hit: identify which §6 pattern (1-6) it is from the characters the message names
4. Apply the matching fix recipe (A-D, ref/emphasis-breakage-deep-dive.md §5)
5. Update `reviewed:` frontmatter to today's date (optional)
6. Re-run to confirm zero hits
7. Check any `==highlight==` by eye (the script covers ** and __ only)
```

Keep this checklist in your weekly maintenance routine if your vault is CJK-heavy. Once-a-quarter audit + on-touch fixes balance thoroughness with effort.
