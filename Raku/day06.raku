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

    my $p2 = solve-part-two($grid);
    say "Part Two: the coordinates of light 2026 is $p2";
}

sub solve-part-one(Grid $grid --> Int) {
    my $c = $grid.extent.centroid;
	return $grid.get($c).id;
}

sub solve-part-two(Grid $grid --> Coord) {
	$grid.print;
    $grid.flipped('N').print;
    $grid.rotated('CCW').print;
    return Coord.origin;
}

sub parse-lights(@input) {
    my %lights = {};
    for @input -> $line {
        my @id-conns = $line.split('-');
        my $id = @id-conns[0].Int;
        my @conns = @id-conns[1]
            .split(',')
            .map( *.Int );

        if %lights{$id}:!exists {
            %lights{$id} = AirfieldLight.new(id => $id);
        }

        for @conns -> $conn {
            %lights{$id}.add-connection($conn);
            if %lights{$conn}:!exists {
                %lights{$conn} = AirfieldLight.new(id => $conn);
            }
            %lights{$conn}.add-connection($id);
        }
    }
    return %lights;
}

sub build-grid(%lights --> Grid) {
    my $grid = Grid.new(rule => ROOK, default => '.');
    my SetHash $positioned-ids = SetHash.new;

    my $corner = %lights.values.grep(*.elems == 2)[0];
    my $p = Coord.origin;
    $grid.set($p, $corner);
    $positioned-ids.set($corner.id);

    while %lights.elems > $positioned-ids.elems {
        my ($pe, $ps, $pse) = offsets($p);
        my $anchor = $grid.get($p);

        if $grid.get-glyph($pe) eq '.' {
            my $east-light-id = ($anchor.connected-ids ∖ $positioned-ids).keys.first;
            if defined($east-light-id) {
                my $east-light = %lights{$east-light-id};
                $grid.set($pe, $east-light);
                $positioned-ids.set($east-light-id);
            }
            else {
                # Go to next row
                $p = Coord.new(x => 0, y => $p.y + 1);
            }
        }
        elsif $grid.get-glyph($ps) eq '.' {
            my $south-light-id = ($anchor.connected-ids ∖ $positioned-ids).keys.first;
            my $south-light = %lights{$south-light-id};
            $grid.set($ps, $south-light);
            $positioned-ids.set($south-light-id);
        }
        elsif $grid.get-glyph($pse) eq '.' {
            my $east-light = $grid.get($pe);
            my $south-light = $grid.get($ps);
            my $se-light-id = ($east-light.connected-ids ∩ $south-light.connected-ids)
                .keys
                .grep($positioned-ids ∌ *)
                .first;
            my $se-light = %lights{$se-light-id};
            $grid.set($pse, $se-light);
            $positioned-ids.set($se-light-id);

            # Move over
            $p = $p.offset('E');
        }
    }

    return $grid;
}

sub offsets(Coord $from-coord) {
    return ( $from-coord.offset('E'), $from-coord.offset('S'), $from-coord.offset('SE') );
}

my class AirfieldLight does GridGlyph {
    has Int $.id is required;
    has SetHash $.connected-ids = SetHash.new;

    method add-connection(Int $id) {
        $.connected-ids.set($id);
        die "Too many connections passed to $.id: " ~ $.connected-ids.raku if $.connected-ids.elems > 4;
    }

    method elems() {
        return $.connected-ids.elems;
    }

    method glyph(--> Str) { ($.id % 10).Str }
}