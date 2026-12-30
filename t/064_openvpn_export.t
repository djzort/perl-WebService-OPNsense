#!perl
use strictures 2;

use Test2::V1               qw( is ok subtest done_testing );
use Test2::Tools::Exception qw( dies );

use HTTP::Response ();
use JSON::MaybeXS ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $CERTREF = 'cert-1';
my $VPNID   = 'server-1';

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

my $PRESETS = {
    openvpn_export => {
        hostname => 'vpn.example.com',
    },
};

sub _export {
    my ($on_request) = @_;
    my $ua = Test::LWP::UserAgent->new;
    $ua->add_handler(
        request_send => sub {
            my ($req) = @_;
            $on_request->($req) if $on_request;
            return HTTP::Response->new(
                HTTP_OK,
                'OK',
                [ 'Content-Type' => 'application/json' ],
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
    return $opn->openvpn_export;
}

sub _body {
    my ($req) = @_;
    return JSON::MaybeXS->new( utf8 => 1 )->decode( $req->content );
}

subtest 'preset commands post the vpnid and the body' => sub {
    my @commands = (
        [ 'store_presets',    'storePresets' ],
        [ 'validate_presets', 'validatePresets' ],
    );
    for my $command (@commands) {
        my ( $method, $action ) = @{$command};
        my $captured;
        my $export = _export(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        );
        $export->$method( $VPNID, $PRESETS );
        is( $captured->method, 'POST', "$method method" );
        is(
            $captured->uri->path,
            "/api/openvpn/export/$action/$VPNID",
            "$method path",
        );
        is( _body($captured), $PRESETS, "$method body" );
    }
};

subtest 'download posts the vpnid and an optional certref' => sub {
    my $captured;
    my $export = _export(
        sub {
            my ($req) = @_;
            $captured = $req;
        },
    );

    $export->download( $VPNID, $CERTREF, $PRESETS );
    is( $captured->method, 'POST', 'method' );
    is(
        $captured->uri->path,
        "/api/openvpn/export/download/$VPNID/$CERTREF",
        'path with certref',
    );
    is( _body($captured), $PRESETS, 'body' );

    $export->download( $VPNID, undef, $PRESETS );
    is(
        $captured->uri->path,
        "/api/openvpn/export/download/$VPNID",
        'path without certref',
    );
};

subtest 'export commands require a vpnid' => sub {
    my $sent   = 0;
    my $export = _export(
        sub {
            $sent++;
        },
    );
    ok( dies { $export->download },            'download' );
    ok( dies { $export->download(q{}) },       'download empty' );
    ok( dies { $export->store_presets },       'store_presets' );
    ok( dies { $export->store_presets(q{}) },  'store_presets empty' );
    ok( dies { $export->validate_presets },    'validate_presets' );
    ok( dies { $export->validate_presets(q{}) }, 'validate_presets empty' );
    is( $sent, 0, 'no request' );
};

done_testing;
