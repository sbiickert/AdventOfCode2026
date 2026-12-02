#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;
#use AOC::Geometry;
#use AOC::Grid;

my $TYPE := 'test';

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 1: Dusty Shed";
    my $file = "../Input/day01_{ $type }.txt";
    my @input = read-grouped-input($file, $index);

    my @ids = @input.map( *.Int );
    my @f-pairs = frequecy-pairs(@ids);

    my @most-common = @f-pairs.head(3);
    my $p1 = [*] @most-common.map( { $_[0] });
    say "Part One: the product of the 3 most common ids is $p1";

    my @least-common = @f-pairs.tail(3);
    my $p2 = [*] @least-common.map( { $_[0] });
    say "Part Two: the product of the 3 least common ids is $p2";
}

sub frequecy-pairs(@ids) {
    return @ids.unique.map( -> $id { ($id , @ids.grep($id).elems) })
                      .sort: { $^b[1] <=> $^a[1] };
}
