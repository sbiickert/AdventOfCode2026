#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 4: Perilous Pier";
    my $file = "../Input/day04_{ $type }.txt";
    my @input = read-grouped-input($file, $index);

    my $p1 = solve-part(@input);
    say "Part One: $p1";

    my $long-barcode = @input.join("");
    my @single-barcode = ($long-barcode);
    my $p2 = solve-part( @single-barcode );

    say "Part Two: $p2";
}

sub solve-part(@barcodes --> Int) {
    my @instructions = @barcodes.map( {minimum-instructions($_.comb)} );
	return [+] @instructions;
}

sub minimum-instructions(@barcode --> Int) {
    my $length = 1;

    while True {
        my @instructions = "?" xx $length;
        my $b-ok = True;

        OFFSETS:
        for 0..$length-1 -> $offset {
            my $index = $offset;

            while $index < @barcode.elems {
                if @instructions[$offset] eq "?" {
                    @instructions[$offset] = @barcode[$index];
                }
                elsif @barcode[$index] eq "?" {}
                elsif @barcode[$index] ne @instructions[$offset] {
                    $b-ok = False;
                    last OFFSETS;
                }
                $index += $length;
            }
        }

        return $length if $b-ok;

        $length += 1;
    }

    return 0; # Will never get here.
}
