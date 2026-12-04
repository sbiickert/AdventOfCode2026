#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;
use AOC::Geometry;
use AOC::Grid;

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 3: Foggy Forest";
    my $file = "../Input/day03_{ $type }.txt";
    my @input = read-grouped-input($file, $index);

    my $map = Grid.new( rule => QUEEN );
    $map.load(@input);
    # $map.print();

    my $p1 = count-squares(map => $map, grid-aligned => True);
    say "Part One: There are $p1 grid-aligned squares.";

    my $p2 = count-squares(map => $map, grid-aligned => False);
    say "Part Two: There are $p2 total squares.";
}


sub count-squares( Grid :$map, Bool :$grid-aligned --> Int) {
    my $count = 0;

    my $all-trees = $map.coords("#").Set;
    for $all-trees.keys -> $tree1 {
        # my $tree1 = $p1.key;
        my @tree2s = $all-trees.keys.grep({ $_.x > $tree1.x && $_.y >= $tree1.y });
        @tree2s = @tree2s.grep( *.y == $tree1.y ) if $grid-aligned;

        for @tree2s -> $tree2 {
            # my $tree2 = $p2.key;
            my $diff = $tree2 - $tree1;
            my $tree3 = Coord.new( x => $tree1.x - $diff.y, y => $tree1.y + $diff.x );
            my $tree4 = $tree3 + $diff;
            if $tree3 (elem) $all-trees && $tree4 (elem) $all-trees {
                $count += 1;
            }
        }
    }

    return $count;
}
