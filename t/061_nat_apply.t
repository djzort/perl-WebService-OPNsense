#!perl
use strictures 2;

use Test2::V1 qw( is ok subtest done_testing );

use HTTP::Response ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $APPLY_PATH = '/api/firewall/filter/apply';
my $REVISION   = '20201230';

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

sub _filter {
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
                '{"status":"ok"}',
            );
        },
    );
    my $opn = WebService::OPNsense->new(
        base_url => 'https://192.0.2.1',
        password => 'secret',
        ua       => $ua,
        username => 'key',
    );
    return $opn->firewall_filter;
}

subtest 'apply posts the action with no revision' => sub {
    my $captured;
    my $filter = _filter(
        sub {
            my ($req) = @_;
            $captured = $req;
        },
    );
    $filter->apply($REVISION);
    is( $captured->method,   'POST',      'method' );
    is( $captured->uri->path, $APPLY_PATH, 'path has no revision' );
};

subtest 'rollback methods are gone' => sub {
    my $filter = _filter();
    ok( !$filter->can('cancel_rollback'), 'cancel_rollback' );
    ok( !$filter->can('revert'),          'revert' );
    ok( !$filter->can('savepoint'),       'savepoint' );
};

done_testing;
