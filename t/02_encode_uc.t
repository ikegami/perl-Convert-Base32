use strict;
use warnings;

use Test::More;
use Test::Exception;

{
    package Default;
    use Convert::Base32;
}

use Convert::Base32 qw( encode_base32_uc decode_base32 );

my @tests = (
    [ ""                     => ''         ],
    [ "\x3a\x27\x0f\x93"     => 'HITQ7EY'  ],
    [ "\x3a\x27\x0f\x93\x2a" => 'HITQ7EZK' ],
);

plan tests => 2 * @tests + 3;

for (@tests) {
    my ($d, $e) = @$_;
    is encode_base32_uc($d), $e, "encode '$e'";
    ok decode_base32($e) eq $d,  "decode '$e'";
}

dies_ok { encode_base32_uc(chr(256)) } 'non-bytes rejected';

ok  defined(&Default::encode_base32),    'encode_base32 exported by default';
ok !defined(&Default::encode_base32_uc), 'encode_base32_uc not exported by default';
