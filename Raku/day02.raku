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

    my $p1 = solve-part(@program1);
    say "Part One: the distance is $p1";

    my @input2 = $type eq 'test' ?? read-grouped-input($file, $index + 4) !! @input1;
    my @program2 = @input2.head().comb;

    @program2 = sort-program(@program2);
    my $p2 = solve-part(@program2);
    say "Part Two: the distance is $p2";
}

sub solve-part(@program --> Int) {
    my $current = 'r';
    my $distance = 0;

    for @program -> $color {
        my $jump = calc-jump(from-color => $current, to-color => $color);
        $distance += $jump;
        $current = $color;
    }

	return $distance;
}

sub sort-program(@program) {
    # sort the program colors for maximum distance
    my %pgm-colors = @program.unique.map( -> $color { ($color => @program.grep($color).elems) });
    my $current = 'r';
    my @sorted = ();

    while %pgm-colors.elems > 0 {
        my $color = farthest-color($current, %pgm-colors.keys);
        for 1..%pgm-colors{$color} -> $i {
            @sorted.append($color);
        }
        %pgm-colors{$color}:delete;
        $current = $color;
    }

    return @sorted;
}

sub farthest-color(Str $from-color, @in-colors --> Str) {
    my @color-distances = @in-colors.map( { ($_, calc-jump(from-color => $from-color, to-color => $_)) })
        .sort: { $^b[1] <=> $^a[1] };
    return @color-distances.head[0];
}

sub calc-jump(:$from-color, :$to-color --> Int) {
    my $from-pos = %PAT{$from-color};
    my $to-pos = %PAT{$to-color};
    my $jump = $to-pos - $from-pos;
    if $jump <= 0 { $jump += 6 }
    return $jump;
}