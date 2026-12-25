#!/usr/bin/env raku

use lib 'lib';
use AOC::Util;
use AOC::Geometry;
use AOC::Grid;

class AirfieldLight {...}

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 6: Obscured Airfield";
    my $file = "../Input/day06_{ $type }.txt";
    my @input = read-grouped-input($file, $index);

    my %lights = parse-lights(@input);
    my $grid = build-grid(%lights);

    my $p1 = solve-part-one($grid);
    say "Part One: the id of the center light is $p1";

    my $p2-goal = $type eq 'test' ?? 7 !! 2026;
    my %p2-align-coords = $type eq 'test'
        ?? {1 => Coord.from-ints(11, 20), 2 => Coord.from-ints(10, 22), 3 => Coord.from-ints(12, 20)}
        !! {1 => Coord.from-ints(47, 30), 2 => Coord.from-ints(29, 59), 3 => Coord.from-ints(56, 35)};

    my $p2 = solve-part-two($grid, $p2-goal, %p2-align-coords);
    say "Part Two: the coordinates of light $p2-goal are $p2";
}

sub solve-part-one(Grid $grid --> Int) {
    my $c = $grid.extent.centroid;
	return $grid.get($c).id;
}

sub solve-part-two(Grid $grid, Int $goal, %align-coords --> Coord) {
    for orientations($grid) -> $g {
        # Correctly oriented when every known light needs the same translation
        my @shifts = %align-coords.map({ .value - where-is-light(.key, $g) });
        return where-is-light($goal, $g) + @shifts.head if @shifts.unique == 1;
    }
    die "No orientation matches the known lights";
}

sub parse-lights(@input) {
    my %lights;
    for @input -> $line {
        my ($id, @conns) = $line.comb(/\d+/)>>.Int;

        for @conns -> $conn {
            (%lights{$id}   //= AirfieldLight.new(:$id)).add-connection($conn);
            (%lights{$conn} //= AirfieldLight.new(id => $conn)).add-connection($id);
        }
    }
    return %lights;
}

sub build-grid(%lights --> Grid) {
    my $grid = Grid.new(rule => ROOK, default => '.');
    my SetHash $positioned-ids = SetHash.new;

    my $corner = %lights.values.first(*.is-corner);
    my $p = Coord.origin;
    $grid.set($p, $corner);
    $positioned-ids.set($corner.id);

    my sub is-empty($coord)   { $grid.get-glyph($coord) eq '.' }
    my sub place($coord, $id) { $grid.set($coord, %lights{$id}); $positioned-ids.set($id) }
    # The unplaced light connected to all of the lights at @coords, if any
    my sub next-light(*@coords) {
        (([∩] @coords.map({ $grid.get($_).connected-ids })) ∖ $positioned-ids).keys.head
    }

    while %lights.elems > $positioned-ids.elems {
        my ($pe, $ps, $pse) = <E S SE>.map({ $p.offset($_) });

        if is-empty($pe) {
            with next-light($p) { place($pe, $_) }
            else                { $p = Coord.new(x => 0, y => $p.y + 1) }  # next row
        }
        elsif is-empty($ps)     { place($ps, next-light($p)) }
        else {
            place($pse, next-light($pe, $ps));
            $p = $pe
        }
    }

    return $grid;
}

sub where-is-light($id, Grid $g --> Coord) {
    $g.coords.first({ $g.get($_).id == $id }) // die "Could not find light with id $id";
}

# The 8 rotations/reflections of a grid, generated on demand
sub orientations(Grid $grid) {
    lazy gather for $grid, $grid.flipped('N') -> $g is copy {
        for ^4 { take $g; $g = $g.rotated('CW') }
    }
}

my class AirfieldLight does GridGlyph {
    has Int $.id is required;
    has SetHash $.connected-ids .= new;

    method add-connection(Int $id) {
        $!connected-ids.set($id);
        die "Too many connections passed to $.id: " ~ $!connected-ids.raku if $!connected-ids.elems > 4;
    }

    method is-corner() {
        return $!connected-ids.elems == 2;
    }

    method glyph(--> Str) { ($.id % 10).Str }
}