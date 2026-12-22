use strict;
use warnings;

use Test::More;

use Convert::Base32 qw( encode_base32 decode_base32 );

my @tests = (
    [ "\x3a\x27\x0f\x93"     => 'hitq7ey'  ],
    [ "\x3a\x27\x0f\x93\x2a" => 'hitq7ezk' ],
);

{
    my @syms = ( 'a'..'z', '2'..'7' );
    my $e;
    my $d;
    for (0..$#syms) {
	my $sym = $syms[$_];
	$e .= "aaaaaaa$sym";
	$d .= pack('C5', 0,0,0,0,$_);
    }
    push @tests, [ $d, $e ];
}

{
    my $d = join '', map chr, 0..255;
    my $e = join '', qw(
	aaaqeayeaudaocajbifqydiob4ibceqtcqkrmfyy
	denbwha5dypsaijcemsckjrhfausukzmfuxc6mbr
	giztinjwg44dsor3hq6t4p2aifbegrcfizduqskk
	jnge2tspkbiveu2ukvlfowczljnvyxk6l5qgcytd
	mrswmz3infvgw3dnnzxxa4lson2hk5txpb4xu634
	pv7h7aebqkbyjbmgq6eitculrsgy5d4qsgjjhfev
	s2lzrgm2tooj3hu7ucq2fi5euwtkpkfjvkv2zlno
	v6yldmvtws23nn5yxg5lxpf5x274bqocypcmlrwh
	zde4vs6mzxhm7ugr2lj5jvow27mntww33to55x7a
	4hrohzhf43t6r2pk5pwo33xp6dy7f47u6x3pp6hz
	7l57z7p674
    );
    push @tests, [ $d, $e ];
}

# Long inputs use a different code path, so check lengths on both
# sides of the threshold, with every possible number of leftover bits.
my @long_lengths = (1020..1030);

plan tests => 3 * @tests + 3 * @long_lengths;

sub hexify {
    my $s = $_[0];
    $s =~ s/(.)/ sprintf '%02X ', ord($1) /seg;
    chop $s;
    return $s;
}

for (@tests) {
    my $d = $_->[0];
    my $e = lc($_->[1]);
    my $E = uc($_->[1]);

    is        encode_base32($d),         $e,  "encode ".hexify($d);
    is hexify(decode_base32($e)), hexify($d), "decode $e";
    is hexify(decode_base32($E)), hexify($d), "decode $E";
}

for my $len (@long_lengths) {
    my $d = substr(join('', map chr, 0..255) x 5, 0, $len);

    # Every 5 bytes encode independently, so build the expected
    # value from short inputs.
    my $e = join '', map encode_base32($_), $d =~ /(.{1,5})/sg;

    my $got = encode_base32($d);

    # Compare the whole string with ok, since is would print both very
    # long strings on failure. Then repeat the check on just the end with
    # is. This is redundant, but the end is where leftover bits are
    # handled, so it gives a short and useful diagnostic.
    ok $got eq $e, "encode $len bytes";
    is substr($got, -8), substr($e, -8), "encode $len bytes (end)";

    ok decode_base32($e) eq $d, "decode $len bytes";
}
