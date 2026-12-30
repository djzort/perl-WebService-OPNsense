#!perl
use strictures 2;

use Test2::V1               qw( is ok subtest done_testing );
use Test2::Tools::Exception qw( dies lives );

use HTTP::Response ();
use JSON::MaybeXS ();
use Test::LWP::UserAgent ();

use constant {
    HTTP_OK => 200,
};

my $FILEID = 'portal1';
my $UUID   = '550e8400-e29b-41d4-a716-446655440000';

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

sub _client {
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

subtest 'template commands use the template controller' => sub {
    my $captured;
    my $opn = _client(
        sub {
            my ($req) = @_;
            $captured = $req;
        },
    );
    my $template = $opn->captive_portal_template;

    $template->search_templates;
    is( $captured->method, 'GET', 'search method' );
    is(
        $captured->uri->path,
        '/api/captiveportal/template/searchTemplates',
        'search path',
    );

    $template->del_template($UUID);
    is( $captured->method, 'POST', 'delete method' );
    is(
        $captured->uri->path,
        "/api/captiveportal/template/delTemplate/$UUID",
        'delete path',
    );
    ok(
        dies { $template->del_template('not-a-uuid') },
        'delete requires a uuid',
    );

    $template->get_template($FILEID);
    is( $captured->method, 'GET', 'get method' );
    is(
        $captured->uri->path,
        "/api/captiveportal/template/getTemplate/$FILEID",
        'get path',
    );
    ok( lives { $template->get_template($FILEID) }, 'fileid is not a uuid' );

    $template->get_template;
    is(
        $captured->uri->path,
        '/api/captiveportal/template/getTemplate',
        'omitted fileid sends no segment',
    );

    my $body = {
        content => '<html></html>',
        name    => 'portal',
        uuid    => $UUID,
    };
    $template->save_template($body);
    is( $captured->method, 'POST', 'save method' );
    is(
        $captured->uri->path,
        '/api/captiveportal/template/saveTemplate',
        'save path has no uuid',
    );
    is(
        JSON::MaybeXS->new( utf8 => 1 )->decode( $captured->content ),
        $body,
        'save body',
    );
};

subtest 'service no longer has template methods' => sub {
    my $opn     = _client();
    my $service = $opn->captive_portal_service;
    ok( !$service->can('del_template'),    'del_template' );
    ok( !$service->can('get_template'),    'get_template' );
    ok( !$service->can('save_template'),   'save_template' );
    ok( !$service->can('search_templates'), 'search_templates' );
    ok( $service->can('reconfigure'), 'reconfigure' );
    ok( $service->can('status'),      'status' );
};

done_testing;
