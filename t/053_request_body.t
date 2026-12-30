#!perl
use strictures 2;

use Test2::V1 qw( is like ok subtest done_testing );

use HTTP::Response       ();
use JSON::MaybeXS        ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $JSON_TYPE = 'application/json';

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

# Return the HTTP::Request the client built.
sub _capture {
    my ($send) = @_;
    my $captured;
    my $ua = Test::LWP::UserAgent->new;
    $ua->add_handler(
        request_send => sub {
            my ($req) = @_;
            $captured = $req;
            return HTTP::Response->new(
                HTTP_OK,
                'OK',
                [ 'Content-Type' => $JSON_TYPE ],
                '{"result":"ok"}',
            );
        },
    );
    my $opn = WebService::OPNsense->new(
        base_url => 'https://192.0.2.1',
        password => 'secret',
        ua       => $ua,
        username => 'key',
    );
    $send->($opn);
    return $captured;
}

subtest 'POST sends a JSON object' => sub {
    my $req = _capture(
        sub {
            my ($opn) = @_;
            $opn->post(
                '/api/core/hasync/set',
                { hasync => { enabled => 1 } },
            );
        },
    );
    is( $req->method, 'POST', 'method' );
    like(
        $req->header('Content-Type'),
        qr{\Aapplication/json\b},
        'content type',
    );
    my $body = JSON::MaybeXS->new( utf8 => 1 )->decode( $req->content );
    is(
        $body,
        { hasync => { enabled => 1 } },
        'nested hash encoded as an object',
    );
};

subtest 'GET sends no content type and an empty body' => sub {
    my $req = _capture(
        sub {
            my ($opn) = @_;
            $opn->get('/api/core/hasync/get');
        },
    );
    is( $req->method, 'GET', 'method' );
    ok( !defined $req->header('Content-Type'), 'no content type' );
    is( $req->content, q{}, 'empty body' );
};

done_testing;
