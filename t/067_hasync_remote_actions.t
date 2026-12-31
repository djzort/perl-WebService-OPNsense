#!perl
use strictures 2;

use Test2::V1               qw( is ok subtest done_testing );
use Test2::Tools::Exception qw( dies );

use HTTP::Response       ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $SERVICE    = 'openvpn instance';
my $SERVICE_ID = 'server 1';

my %ACTIONS = (
    restart     => 'restart',
    restart_all => 'restartAll',
    start       => 'start',
    stop        => 'stop',
);

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

sub _hasync {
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
    return $opn->hasync;
}

subtest 'private remote_service action is gone' => sub {
    my $ha = _hasync();
    ok( !$ha->can('remote_service'), 'no remote_service method' );
};

subtest 'remote actions post the bare command with no arguments' => sub {
    for my $method ( sort keys %ACTIONS ) {
        my $captured;
        my $ha = _hasync(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        );

        my $result = $ha->$method;
        is( $result,           { result => 'ok' }, "$method response" );
        is( $captured->method, 'POST',             "$method method" );
        is(
            $captured->uri->path,
            "/api/core/hasync_status/$ACTIONS{$method}",
            "$method path",
        );
    }
};

subtest 'remote actions post optional service and service_id' => sub {
    for my $method ( sort keys %ACTIONS ) {
        my $captured;
        my $ha = _hasync(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        );

        $ha->$method($SERVICE);
        is(
            $captured->uri->path,
            "/api/core/hasync_status/$ACTIONS{$method}/openvpn%20instance",
            "$method path with service",
        );

        $ha->$method( $SERVICE, $SERVICE_ID );
        is(
            $captured->uri->path,
            "/api/core/hasync_status/$ACTIONS{$method}/openvpn%20instance/server%201",
            "$method path with service_id",
        );
    }
};

subtest 'empty optional arguments are omitted' => sub {
    my $captured;
    my $ha = _hasync(
        sub {
            my ($req) = @_;
            $captured = $req;
        },
    );

    $ha->start( q{}, q{} );
    is(
        $captured->uri->path,
        '/api/core/hasync_status/start',
        'empty strings omitted',
    );
    $ha->start( $SERVICE, q{} );
    is(
        $captured->uri->path,
        '/api/core/hasync_status/start/openvpn%20instance',
        'empty service_id omitted',
    );
};

subtest 'service_id requires service' => sub {
    my $sent = 0;
    my $ha   = _hasync(
        sub {
            $sent++;
        },
    );
    ok( dies { $ha->start( undef, $SERVICE_ID ) }, 'start undef service' );
    ok( dies { $ha->start( q{},   $SERVICE_ID ) }, 'start empty service' );
    ok( dies { $ha->stop( undef, $SERVICE_ID ) }, 'stop' );
    is( $sent, 0, 'no request' );
};

done_testing;
