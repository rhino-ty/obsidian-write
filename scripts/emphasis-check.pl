#!/usr/bin/env perl
#
# emphasis-check.pl — Find bold markers that will render as literal asterisks.
#
# Usage: perl scripts/emphasis-check.pl FILE.md [FILE.md ...]
# Output: <file>:<line>: [open|close|unpaired] <why> :: <line text>
# Exit:   0 when nothing is found, 1 otherwise.
#
# Why a parser rule and not a regex: whether `**` breaks depends on which side
# of the bold it sits on. `"**용어**"` is the recommended fix and renders fine,
# yet a regex for "punctuation next to ** next to a letter" flags it, because it
# cannot tell an opening `**` from a closing one. Up to 0.3.0 the self-check
# did exactly that and flagged its own fixes.
#
# This applies CommonMark 0.31.2 §6.2 to each `**` / `__` / `***` run:
#   left-flanking  = next char not whitespace, and (next not punctuation, or
#                    prev is whitespace or punctuation)
#   right-flanking = prev char not whitespace, and (prev not punctuation, or
#                    next is whitespace or punctuation)
#   `**` opens iff left-flanking, closes iff right-flanking.
#   `__` additionally may not open inside a word or close inside a word.
# Punctuation = Unicode P or S category (0.31.2), so `·` `$` `「` `。` count.
# Runs of the same marker on a line are read as alternating open / close, which
# is what the writer meant; a run that cannot play its role is reported.
#
# Skipped: frontmatter, fenced code, inline code and `$math$` contents (their
# delimiters are kept, because a backtick or `$` next to `**` does matter),
# escaped markers, horizontal rules. Bold spanning two lines of one paragraph
# is reported as [unpaired]: rare in vault notes, and worth a look when it occurs.

use strict;
use warnings;
use utf8;
use Encode qw(decode);
binmode STDOUT, ':encoding(UTF-8)';

my $hits = 0;

sub ws { my $c = shift; return $c eq '' || $c =~ /^[\p{Zs}\t\r\n\f]$/ }
sub pu { my $c = shift; return $c ne '' && $c =~ /^[\p{P}\p{S}]$/ }

for my $file (@ARGV) {
  my $name = decode("UTF-8", $file);
  open(my $fh, '<:encoding(UTF-8)', $file) or do { warn "skip: $file: $!\n"; next };
  my ($code, $fm) = (0, 0);
  while (my $raw = <$fh>) {
    chomp $raw;
    if ($. == 1 && $raw =~ /^---\s*$/) { $fm = 1; next }
    if ($fm) { $fm = 0 if $raw =~ /^---\s*$/; next }
    if ($raw =~ /^\s*(?:>\s*)*(?:```|~~~)/) { $code = !$code; next }
    next if $code;

    my $l = $raw;
    $l =~ s/(`+)(.+?)\1/$1 . ('x' x length($2)) . $1/ge;              # inline code
    $l =~ s/\$(?=\S)([^\$]*?\S)\$/'$' . ('x' x length($1)) . '$'/ge;    # inline math
    $l =~ s/\\[\\*_]/xx/g;                                              # escapes
    next if $l =~ /^\s*(?:[*_-]\s*){3,}$/;                              # hr

    my %runs;
    while ($l =~ /(\*+|_+)/g) {
      my ($s, $e) = ($-[0], $+[0]);
      my $n = $e - $s;
      next unless $n == 2 || $n == 3;
      push @{ $runs{ substr($l, $s, 1) } }, [$s, $e];
    }

    for my $ch (sort keys %runs) {
      my @r = @{ $runs{$ch} };
      for my $i (0 .. $#r) {
        my ($s, $e) = @{ $r[$i] };
        my $prev = $s > 0 ? substr($l, $s - 1, 1) : '';
        my $next = $e < length($l) ? substr($l, $e, 1) : '';
        my $left  = !ws($next) && (!pu($next) || ws($prev) || pu($prev));
        my $right = !ws($prev) && (!pu($prev) || ws($next) || pu($next));
        my ($open, $close) = ($left, $right);
        if ($ch eq '_') {
          $open  = $left  && (!$right || pu($prev));
          $close = $right && (!$left  || pu($next));
        }
        my $mark = substr($l, $s, $e - $s);
        my $ctx = sprintf('%s between "%s" and "%s"', $mark,
                          $prev eq '' ? 'line start' : $prev,
                          $next eq '' ? 'line end' : $next);
        my $msg;
        if ($i == $#r && $i % 2 == 0) {
          $msg = "[unpaired] $ctx has no partner on this line";
        } elsif ($i % 2 == 0 && !$open) {
          $msg = "[open] $ctx cannot open bold";
        } elsif ($i % 2 == 1 && !$close) {
          $msg = "[close] $ctx cannot close bold";
        }
        next unless $msg;
        print "$name:$.: $msg :: $raw\n";
        $hits++;
      }
    }
  }
  close $fh;
}

exit($hits ? 1 : 0);
