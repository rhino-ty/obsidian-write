#!/usr/bin/env bash
#
# audit-vault.sh — The obsidian-write self-check (SKILL.md §10), for one note,
# several notes, or a whole vault.
#
# Usage:
#   ./scripts/audit-vault.sh NOTE.md                   # one note (the post-write check)
#   ./scripts/audit-vault.sh /path/to/vault            # every .md under a folder
#   ./scripts/audit-vault.sh a.md b.md notes/          # any mix of files and folders
#   ./scripts/audit-vault.sh --korean-italic NOTE.md   # also flag Korean italic
#                                                      # (two-tier emphasis policy ON)
#   ./scripts/audit-vault.sh -q PATH                   # summary only
#
# Checks:
#   emphasis   `**` / `__` that will render as literal asterisks, decided by the
#              CommonMark flanking rule (scripts/emphasis-check.pl), so the
#              recommended fixes such as `"**용어**"` are not flagged
#   h1         `# ` in the body (Inline Title already renders the filename)
#   numbered   `## 1. Topic` style headings
#   hr         a `---` rule not followed by an h2 (rules separate h2 sections only)
#   italic     `*x*` on a line holding Hangul, only with --korean-italic
#
# Skipped by design: frontmatter, fenced code, inline code, and line 1 when it is
# exactly `# <the file's own name>` (the outer title of this repo's examples/).
#
# Exit code: 0 if zero hits, 1 if any (CI-friendly), 2 on bad arguments.
# Requires: bash 3.2+ and perl 5.8+ (macOS stock tools are enough). No grep -P.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
QUIET=0
ITALIC=0
targets=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    -q|--quiet)      QUIET=1 ;;
    --korean-italic) ITALIC=1 ;;
    -h|--help)       sed -n '3,26p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*)              echo "unknown option: $1" >&2; exit 2 ;;
    *)               targets+=("$1") ;;
  esac
  shift
done
[ "${#targets[@]}" -eq 0 ] && targets=(".")

files=()
for t in "${targets[@]}"; do
  if [ -d "$t" ]; then
    while IFS= read -r -d '' f; do files+=("$f"); done \
      < <(find "$t" -type f -name '*.md' -not -path '*/.obsidian/*' -not -path '*/.git/*' -print0)
  elif [ -f "$t" ]; then
    files+=("$t")
  else
    echo "Error: $t is not a file or directory" >&2
    exit 2
  fi
done

if [ -t 1 ]; then YEL=$'\033[33m'; GRN=$'\033[32m'; RST=$'\033[0m'; else YEL="" GRN="" RST=""; fi

n_emph=0 n_h1=0 n_num=0 n_hr=0 n_ital=0
hit_files=0

report() {  # label output -> prints and returns the hit count via $count
  count=0
  [ -z "$2" ] && return
  count=$(printf '%s\n' "$2" | wc -l | tr -d ' ')
  [ "$QUIET" -eq 0 ] && printf '%s── %s ──%s\n%s\n' "$YEL" "$1" "$RST" "$2"
}

for f in ${files[@]+"${files[@]}"}; do
  file_hits=0

  out=$(perl "$SCRIPT_DIR/emphasis-check.pl" "$f")
  report "emphasis breakage" "$out"; n_emph=$((n_emph + count)); file_hits=$((file_hits + count))

  # h1, numbered headings and stray rules share one pass: same skips, same state.
  out=$(perl -CSDA -ne '
    BEGIN { $base = shift @ARGV; $base =~ s{.*/}{} }
    chomp;
    if ($. == 1 && /^---\s*$/) { $fm = 1; next }
    if ($fm) { $fm = 0 if /^---\s*$/; next }
    if (/^\s*(?:>\s*)*(?:```|~~~)/) { $code = !$code; next }
    next if $code;
    if ($hr && /\S/) { print "$ARGV:$hr: [hr] --- not followed by an h2 (next: $_)\n" unless /^## /; $hr = 0 }
    next if $. == 1 && $_ eq "# $base";
    print "$ARGV:$.: [h1] $_\n"       if /^# /;
    print "$ARGV:$.: [numbered] $_\n" if /^#{2,6} [0-9]+\. /;
    $hr = $. if /^---\s*$/;
  ' "$f" "$f")
  report "headings and rules" "$out"
  c_h1=$(printf '%s' "$out" | grep -c '\[h1\]'); c_num=$(printf '%s' "$out" | grep -c '\[numbered\]')
  n_h1=$((n_h1 + c_h1)); n_num=$((n_num + c_num)); n_hr=$((n_hr + count - c_h1 - c_num)); file_hits=$((file_hits + count))

  if [ "$ITALIC" -eq 1 ]; then
    out=$(perl -CSDA -ne '
      chomp;
      if ($. == 1 && /^---\s*$/) { $fm = 1; next }
      if ($fm) { $fm = 0 if /^---\s*$/; next }
      if (/^\s*(?:>\s*)*(?:```|~~~)/) { $code = !$code; next }
      next if $code;
      ($l = $_) =~ s/`[^`]*`//g; $l =~ s/\*\*[^*]+\*\*//g;
      print "$ARGV:$.: [italic] $_\n" if $l =~ /(?<!\*)\*[^\s*][^*]*(?<=\S)\*(?!\*)/ && $l =~ /\p{Hangul}/;
    ' "$f")
    report "Korean italic" "$out"; n_ital=$((n_ital + count)); file_hits=$((file_hits + count))
  fi

  [ "$file_hits" -gt 0 ] && hit_files=$((hit_files + 1))
done

total=$((n_emph + n_h1 + n_num + n_hr + n_ital))
echo
echo "${GRN}── Audit summary ──${RST}"
echo "Files scanned:     ${#files[@]}"
echo "Files with hits:   $hit_files"
echo "Emphasis breakage: $n_emph"
echo "h1 in body:        $n_h1"
echo "Numbered headings: $n_num"
echo "Stray --- rules:   $n_hr"
[ "$ITALIC" -eq 1 ] && echo "Korean italic:     $n_ital"
echo "Total hits:        $total"

[ "$total" -gt 0 ] && exit 1
exit 0
