#!/bin/false
# ABSTRACT: Captive portal template controller
# PODNAME: WebService::OPNsense::CaptivePortal::Template
use strictures 2;

package WebService::OPNsense::CaptivePortal::Template;

use Moo;
use WebService::OPNsense::Normalize qw( validate_uuid );
use namespace::clean;

has client => ( is => 'ro', required => 1 );

sub _api_path {
    return '/api/captiveportal/template';
}

with 'WebService::OPNsense::Role::APIPath';

sub del_template {
    my ( $self, $uuid ) = @_;
    validate_uuid($uuid);
    my $uri = $self->_path( 'delTemplate/{uuid}', uuid => $uuid );

    return $self->client->post($uri);
}

sub get_template {
    my ( $self, $fileid ) = @_;
    my $uri = $self->_path( 'getTemplate{/fileid}', fileid => $fileid );

    return $self->client->get($uri);
}

sub save_template {
    my ( $self, $template_data ) = @_;
    my $uri = $self->_path('saveTemplate');

    return $self->client->post(
        $uri,
        $template_data,
    );
}

sub search_templates {
    my ( $self, %params ) = @_;
    my $uri = $self->_path('searchTemplates');

    return $self->client->get( $uri, \%params );
}

1;

__END__

=pod

=head1 SYNOPSIS

    my $cp_template = $opn->captive_portal_template;

    my $templates = $cp_template->search_templates;

=head1 DESCRIPTION

Manages captive portal templates.

=head1 METHODS

=head2 del_template

    my $result = $cp_template->del_template($uuid);

Deletes a template by UUID.  Throws if C<$uuid> is not a valid UUID.

=head2 get_template

    my $template = $cp_template->get_template;
    my $template = $cp_template->get_template($fileid);

Downloads a template archive.  C<$fileid> is optional and is not a UUID.
Omitted, the API uses C<default>.

=head2 save_template

    my $result = $cp_template->save_template($template_data);

Creates or updates a template.  C<$template_data> carries C<name>,
C<content>, and an optional C<uuid>.  The UUID is not a path segment.

=head2 search_templates

    my $templates = $cp_template->search_templates(%params);

Searches for captive portal templates.

=head2 client

    my $http_client = $cp_template->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense::Role::APIPath>

=cut
