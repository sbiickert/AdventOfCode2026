#!/usr/bin/env raku

use lib $*PROGRAM.sibling('lib');
use AOC::Util;
#use AOC::Geometry;
#use AOC::Grid;

sub MAIN(Str $type = 'test', $index = 0) {
    say "Advent of Code 2026, Day 5: Rhythmic Factory";
    my $file = "../Input/day05_{ $type }.txt";
    my @input = read-grouped-input($file, $index);

    my @buttons = parse-buttons(@input.first);
    # test-buttons;

    my $p1 = solve-part-one(@buttons);
    say "Part One: the sum of the reachable numbers in 3 presses is $p1";

    my $p2 = solve-part-two(@buttons);
    say "Part Two: the sum of all reachable numbers is $p2";
}

sub solve-part-one(@buttons --> Int) {
    my $results = press-buttons-p1(@buttons, "0", 1);
	return $results.keys.sum;
}

sub press-buttons-p1(@buttons, Str $current, Int $depth) {
    my $results = SetHash.new();
    return $results if $depth > 3;

    for @buttons -> %b {
        my $result = apply-button(%b, $current);
        $results.set($result);
        my $recursive = press-buttons-p1(@buttons, $result, $depth + 1);
        $results = $results ∪ $recursive;
    }
    
    return $results;
}

sub solve-part-two(@buttons --> Int) {
	my $results = SetHash.new;
    press-buttons-p2(@buttons, "0", $results);
	return $results.keys.sum;
}

sub press-buttons-p2(@buttons, Str $current, SetHash $values is rw) {
    return if $values ∋ $current;
    $values.set($current);

    for @buttons -> %b {
        my $result = apply-button(%b, $current);
        press-buttons-p2(@buttons, $result, $values);
    }
}

sub apply-button(%button, Str $to-value --> Str) {
    my $result = "err";
    given %button{'type'} {
        when 'append'   { $result =  $to-value eq "0" ?? %button{'v1'} !! $to-value ~ %button{'v1'}; }
        when 'mult'     { $result =  ($to-value.Int * %button{'v1'}).Str }
        when 'div'      { $result =  ($to-value.Int / %button{'v1'}).floor.Str }
        when 'replace'  { $result =  $to-value.subst( %button{'v1'}, %button{'v2'}, :g ) }
        when 'oct'      { $result =  $to-value.Int.base(8) }
        when 'bksp'     { $result =  $to-value.chars <= 1 ?? "0" !! $to-value.chop }
        default         { $result =  'err' }
    }
    return $result.chars > 4 ?? $to-value !! $result;
}

sub parse-buttons($input-line) {
    my @defns = $input-line.split(' ');
    return @defns.map(-> $d { parse-button($d) });
}

sub parse-button(Str $defn) {
    my %button =  defn => $defn ;
    if $defn ~~ / \[ ( \d+ ) \] / {
        %button{'type'} = 'append';
        %button{'v1'} = $0.Str;
    }
    elsif $defn ~~ / \[ \* (\d+) \] /  {
        %button{'type'} = 'mult';
        %button{'v1'} = $0.Str;
    }
    elsif $defn ~~ / \[ \/ (\d+) \] / {
        %button{'type'} = 'div';
        %button{'v1'} = $0.Str;
    }
    elsif $defn ~~ / \[ (\d+) \-\> (\d+) \] / {
        %button{'type'} = 'replace';
        %button{'v1'} = $0.Str;
        %button{'v2'} = $1.Str;
    }
    elsif $defn eq '[oct]' {
        %button{'type'} = 'oct';
    }
    elsif $defn eq '[bksp]' {
        %button{'type'} = 'bksp';
    }
    return %button;
}

sub test-buttons() {
    my @vals =  ["0",   "3",   "0",     "123",   "118",  "16",   "101",    "0",      "123",   "173",   "1",      "26",     "123",    "1234", "8000"];
    my @defns = ["[3]", "[3]", "[*11]", "[*11]", "[/7]", "[/7]", "[1->8]", "[0->8]", "[oct]", "[oct]", "[bksp]", "[bksp]", "[bksp]", "[3]",  "[*2]"];
    my @outs =  ["3",   "33",  "0",     "1353",  "16",   "2",    "808",    "8",      "173",   "255",   "0",      "2",      "12",     "1234", "8000"];
 
    for 0..@vals.end -> $i {
        my %b = parse-button(@defns[$i]);
        my $r = apply-button(%b, @vals[$i]);
        die "Button %b{'defn'} applied to value @vals[$i] returned $r, not @outs[$i]" unless $r eq @outs[$i];
    }
}
