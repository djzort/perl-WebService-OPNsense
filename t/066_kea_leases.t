#!perl
use strictures 2;

use Test2::V1 qw( is ok subtest done_testing );

use HTTP::Response       ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $OLD_SOURCE = 'lib/WebService/OPNsense/Kea/Leases.pm';

my %LEASES = (
    kea_leases4 => {
        class   => 'WebService::OPNsense::Kea::Leases4',
        encoded => '192.0.2.10%2C192.0.2.11',
        ips     => '192.0.2.10,192.0.2.11',
        path    => '/api/kea/leases4',
    },
    kea_leases6 => {
        class   => 'WebService::OPNsense::Kea::Leases6',
        encoded => '2001%3Adb8%3A%3A10',
        ips     => '2001:db8::10',
        path    => '/api/kea/leases6',
    },
);

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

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

subtest 'old accessor and module are gone' => sub {
    ok( !-f $OLD_SOURCE,                          'source file is gone' );
    ok( !WebService::OPNsense->can('kea_leases'), 'no kea_leases accessor' );
};

subtest 'versioned accessors return the matching classes' => sub {
    for my $accessor ( sort keys %LEASES ) {
        my $leases = _opn()->$accessor;
        ok(
            $leases->isa( $LEASES{$accessor}->{class} ),
            "$accessor class",
        );
    }
};

subtest 'search gets the versioned path with query params' => sub {
    for my $accessor ( sort keys %LEASES ) {
        my $spec = $LEASES{$accessor};
        my $captured;
        my $leases = _opn(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        )->$accessor;

        my $result = $leases->search( current => 1, rowCount => 50 );
        is( $result,           { result => 'ok' }, "$accessor response" );
        is( $captured->method, 'GET',              "$accessor method" );
        is(
            $captured->uri->path,
            "$spec->{path}/search",
            "$accessor path",
        );
        my %query = $captured->uri->query_form;
        is(
            \%query,
            { current => '1', rowCount => '50' },
            "$accessor query",
        );
    }
};

subtest 'del_lease posts the versioned path without ips' => sub {
    for my $accessor ( sort keys %LEASES ) {
        my $spec = $LEASES{$accessor};
        my $captured;
        my $leases = _opn(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        )->$accessor;

        $leases->del_lease;
        is( $captured->method, 'POST', "$accessor method" );
        is(
            $captured->uri->path,
            "$spec->{path}/delLease",
            "$accessor path",
        );
    }
};

subtest 'del_lease encodes ips in the versioned path' => sub {
    for my $accessor ( sort keys %LEASES ) {
        my $spec = $LEASES{$accessor};
        my $captured;
        my $leases = _opn(
            sub {
                my ($req) = @_;
                $captured = $req;
            },
        )->$accessor;

        my $result = $leases->del_lease( $spec->{ips} );
        is( $result,           { result => 'ok' }, "$accessor response" );
        is( $captured->method, 'POST',             "$accessor method" );
        is(
            $captured->uri->path,
            "$spec->{path}/delLease/$spec->{encoded}",
            "$accessor path",
        );
    }
};

done_testing;
