#!perl
use strictures 2;

use Test2::V1               qw( is ok subtest done_testing );
use Test2::Tools::Exception qw( dies );

use HTTP::Response ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $INSTANCE_ID = 'server-1';

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

sub _service {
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
    return $opn->openvpn_service;
}

subtest 'instance commands post the id' => sub {
    my @commands = (
        [ 'restart_service', 'restartService' ],
        [ 'start_service',   'startService' ],
        [ 'stop_service',    'stopService' ],
    );
    for my $command (@commands) {
        my ( $method, $action ) = @{$command};
        my $captured;
        my $service = _service(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        );
        $service->$method($INSTANCE_ID);
        is( $captured->method, 'POST', "$method method" );
        is(
            $captured->uri->path,
            "/api/openvpn/service/$action/$INSTANCE_ID",
            "$method path",
        );
    }
};

subtest 'instance commands require an id' => sub {
    my $sent    = 0;
    my $service = _service(
        sub {
            $sent++;
        },
    );
    ok( dies { $service->restart_service },      'restart_service' );
    ok( dies { $service->restart_service(q{}) }, 'restart_service empty' );
    ok( dies { $service->start_service },        'start_service' );
    ok( dies { $service->start_service(q{}) },   'start_service empty' );
    ok( dies { $service->stop_service },         'stop_service' );
    ok( dies { $service->stop_service(q{}) },    'stop_service empty' );
    is( $sent, 0, 'no request' );
};

done_testing;
