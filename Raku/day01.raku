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

    my $p1 = solve-part-one(@ids);
    say "Part One: the product of the 3 most common ids is $p1";

    my $p2 = solve-part-two(@ids);
    say "Part Two: the product of the 3 least common ids is $p2";
}

sub solve-part-one(@ids --> Int) {
    my @f-pairs = frequecy-pairs(@ids);
    my @sorted = @f-pairs.sort: { $^b[1] <=> $^a[1] };
    @sorted = @sorted[0..2];
	return [*] @sorted.map( { $_[0] });
}

sub solve-part-two(@ids --> Int) {
    my @f-pairs = frequecy-pairs(@ids);
    my @sorted = @f-pairs.sort: { $^a[1] <=> $^b[1] };
    @sorted = @sorted[0..2];
	return [*] @sorted.map( { $_[0] });
}

sub frequecy-pairs(@ids) {
    my Int %freq{Int} = {};

    for @ids -> $id {
        %freq{$id}++;
    }
    
    return %freq.kv.map( -> $a, $b { ($a, $b)} );
}
