#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;
#use AOC::Geometry;
#use AOC::Grid;

my %PAT := { "r" => 0, 'o' => 1, 'y' => 2, 'g' => 3, 'b' => 4, 'v' => 5 };

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 2: Fulminating Farmland";
    my $file = "../Input/day02_{ $type }.txt";

    my @input1 = read-grouped-input($file, $index);
    my @program1 = @input1.head().comb;

    my $p1 = solve-part-one(@program1);
    say "Part One: the distance is $p1";

    my @input2 = $type eq 'test' ?? read-grouped-input($file, $index + 4) !! @input1;
    my @program2 = @input2.head().comb;

    my $p2 = solve-part-two(@program2);
    say "Part Two: the distance is $p2";
}

sub solve-part-one(@program --> Int) {
    my $current = 'r';
    my $distance = 0;

    for @program -> $color {
        my $jump = calc-jump(from-color => $current, to-color => $color);
        $distance += $jump;
        $current = $color;
    }

	return $distance;
}

sub solve-part-two(@program --> Int) {
	my %pgm-colors = @program.unique.map( -> $color { ($color => @program.grep($color).elems) });

    my $current = 'r';
    my $distance = 0;
   
    while %pgm-colors.elems > 0 {
        my $max-jump = 0;
        my $max-jump-color = '';
        for %pgm-colors.keys -> $color {
            my $jump = calc-jump(from-color => $current, to-color => $color);
            if $jump > $max-jump {
                $max-jump = $jump;
                $max-jump-color = $color;
            }
        }

        $distance += $max-jump;
        my $count = %pgm-colors{$max-jump-color};
        
        if $count <= 1 {
            %pgm-colors{$max-jump-color}:delete;
        }
        else {
            %pgm-colors{$max-jump-color} = $count - 1;
        }

        $current = $max-jump-color;
    }

    return $distance;
}

sub calc-jump(:$from-color, :$to-color --> Int) {
    my $from-pos = %PAT{$from-color};
    my $to-pos = %PAT{$to-color};
    my $jump = $to-pos - $from-pos;
    if $jump <= 0 { $jump += 6 }
    return $jump;
}