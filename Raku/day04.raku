#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 4: Perilous Pier";
    my $file = "../Input/day04_{ $type }.txt";
    my @input = read-grouped-input($file, $index);

    my $p1 = solve-part(@input);
    say "Part One: $p1";

    my $p2 = solve-part([@input.join]);
    say "Part Two: $p2";
}

sub solve-part(@barcodes --> Int) {
    @barcodes.map(*.comb.&minimum-instructions).sum;
}

sub minimum-instructions(@barcode --> Int) {
    (1..*).first: -> $length {
        my @instructions = "?" xx $length;
        my $b-ok = True;

        FAIL:
        for ^$length -> $offset {
            my $index = $offset;

            while $index < +@barcode {
                if @instructions[$offset] eq "?" {
                    @instructions[$offset] = @barcode[$index];
                }
                elsif @barcode[$index] eq "?" {}
                elsif @barcode[$index] ne @instructions[$offset] {
                    $b-ok = False;
                    last FAIL;
                }
                $index += $length;
            }
        }

        $b-ok;
    }
}
