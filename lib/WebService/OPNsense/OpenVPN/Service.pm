#!/bin/false
# ABSTRACT: OpenVPN service controller
# PODNAME: WebService::OPNsense::OpenVPN::Service
use strictures 2;

package WebService::OPNsense::OpenVPN::Service;

use Carp qw( croak );
use Moo;
use namespace::clean;

has client => ( is => 'ro', required => 1 );

sub _api_path {
    return '/api/openvpn/service';
}

with 'WebService::OPNsense::Role::APIPath';

sub search_sessions {
    my ( $self, %params ) = @_;
    my $uri = $self->_path('searchSessions');
    return $self->client->get( $uri, \%params );
}

sub search_routes {
    my ( $self, %params ) = @_;
    my $uri = $self->_path('searchRoutes');
    return $self->client->get( $uri, \%params );
}

sub kill_session {
    my ( $self, $session_data ) = @_;
    my $uri = $self->_path('killSession');
    return $self->client->post( $uri, $session_data );
}

sub reconfigure {
    my ($self) = @_;
    my $uri = $self->_path('reconfigure');
    return $self->client->post($uri);
}

sub restart_service {
    my ( $self, $id ) = @_;
    _require_id( 'restart_service', $id );
    my $uri = $self->_path( 'restartService/{id}', id => $id );

    return $self->client->post($uri);
}

sub start_service {
    my ( $self, $id ) = @_;
    _require_id( 'start_service', $id );
    my $uri = $self->_path( 'startService/{id}', id => $id );

    return $self->client->post($uri);
}

sub stop_service {
    my ( $self, $id ) = @_;
    _require_id( 'stop_service', $id );
    my $uri = $self->_path( 'stopService/{id}', id => $id );

    return $self->client->post($uri);
}

sub _require_id {
    my ( $method, $id ) = @_;
    if ( !defined $id || !length $id ) {
        croak "$method requires the id parameter";
    }
    return;
}

1;

__END__

=pod

=head1 SYNOPSIS

    my $service = $opn->openvpn_service;

    # Query sessions
    my $sessions = $service->search_sessions(current => 1);

    # Manage service
    $service->restart_service($id);
    $service->reconfigure;

=head1 DESCRIPTION

Manages the OpenVPN service and queries active sessions
and routes.

=head1 METHODS

=head2 search_sessions

    my $results = $service->search_sessions(%params);

Searches for active OpenVPN sessions.

=head2 search_routes

    my $results = $service->search_routes(%params);

Searches for OpenVPN routing table entries.

=head2 kill_session

    my $result = $service->kill_session($session_data);

Kills an active VPN session.

=head2 reconfigure

    my $result = $service->reconfigure;

Reconfigures the OpenVPN service.

=head2 restart_service

    my $result = $service->restart_service($id);

Restarts one OpenVPN instance.  Throws if C<$id> is missing.

=head2 start_service

    my $result = $service->start_service($id);

Starts one OpenVPN instance.  Throws if C<$id> is missing.

=head2 stop_service

    my $result = $service->stop_service($id);

Stops one OpenVPN instance.  Throws if C<$id> is missing.

=head2 client

    my $http_client = $service->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense::Role::APIPath>

=cut
