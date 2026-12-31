#!perl
use strictures 2;

use Test2::V1               qw( is ok subtest done_testing );
use Test2::Tools::Exception qw( dies );

use HTTP::Response       ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $UUID        = '12345678-1234-4234-8234-123456789012';
my $TOGGLE_PATH = "/api/firewall/alias/toggleItem/$UUID";

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense                 ();
use WebService::OPNsense::Role::ItemCrud ();

sub _opn {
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
    return WebService::OPNsense->new(
        base_url => 'https://192.0.2.1',
        password => 'secret',
        ua       => $ua,
        username => 'key',
    );
}

subtest 'only firewall alias exposes toggle_item' => sub {
    ok( _opn()->firewall_alias->can('toggle_item'), 'firewall_alias' );
    for my $accessor (qw( firewall_category ipsec_key_pairs ipsec_pre_shared_keys )) {
        my $controller = _opn()->$accessor;
        ok( !$controller->can('toggle_item'), "$accessor has no toggle_item" );
    }
    ok(
        !WebService::OPNsense::Role::ItemCrud->can('toggle_item'),
        'Role::ItemCrud has no toggle_item',
    );
};

subtest 'toggle_item posts the uuid with an optional enabled segment' => sub {
    my $captured;
    my $alias = _opn(
        sub {
            my ($req) = @_;
            $captured = $req;
        },
    )->firewall_alias;

    my $result = $alias->toggle_item($UUID);
    is( $result,              { result => 'ok' }, 'response' );
    is( $captured->method,    'POST',             'method' );
    is( $captured->uri->path, $TOGGLE_PATH,       'path without enabled' );

    $alias->toggle_item( $UUID, 1 );
    is( $captured->method,    'POST',           'enabled method' );
    is( $captured->uri->path, "$TOGGLE_PATH/1", 'path with enabled' );

    $alias->toggle_item( $UUID, 0 );
    is( $captured->method,    'POST',           'disabled method' );
    is( $captured->uri->path, "$TOGGLE_PATH/0", 'path with disabled' );
};

subtest 'toggle_item requires a valid uuid' => sub {
    my $sent  = 0;
    my $alias = _opn(
        sub {
            $sent++;
        },
    )->firewall_alias;
    ok( dies { $alias->toggle_item },               'undef uuid' );
    ok( dies { $alias->toggle_item(q{}) },          'empty uuid' );
    ok( dies { $alias->toggle_item('not-a-uuid') }, 'invalid uuid' );
    is( $sent, 0, 'no request' );
};

done_testing;
