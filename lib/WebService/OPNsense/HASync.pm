#!/bin/false
# ABSTRACT: High availability sync controller
# PODNAME: WebService::OPNsense::HASync
use strictures 2;

package WebService::OPNsense::HASync;

use Carp qw( croak );
use Moo;
use namespace::clean;

has client => ( is => 'ro', required => 1 );

sub _api_path {
    return '/api/core/hasync_status';
}

with 'WebService::OPNsense::Role::APIPath';

sub get {
    my ($self) = @_;
    return $self->client->get('/api/core/hasync/get');
}

sub set_settings {
    my ( $self, $settings_data ) = @_;
    return $self->client->post( '/api/core/hasync/set', $settings_data );
}

sub reconfigure {
    my ($self) = @_;
    return $self->client->post('/api/core/hasync/reconfigure');
}

sub version {
    my ($self) = @_;
    return $self->client->get('/api/core/hasync_status/version');
}

sub services {
    my ($self) = @_;
    return $self->client->get('/api/core/hasync_status/services');
}

sub start {
    my ( $self, $service, $service_id ) = @_;
    my $uri = $self->_remote_action( 'start', $service, $service_id );

    return $self->client->post($uri);
}

sub stop {
    my ( $self, $service, $service_id ) = @_;
    my $uri = $self->_remote_action( 'stop', $service, $service_id );

    return $self->client->post($uri);
}

sub restart {
    my ( $self, $service, $service_id ) = @_;
    my $uri = $self->_remote_action( 'restart', $service, $service_id );

    return $self->client->post($uri);
}

sub restart_all {
    my ( $self, $service, $service_id ) = @_;
    my $uri = $self->_remote_action( 'restartAll', $service, $service_id );

    return $self->client->post($uri);
}

sub _remote_action {
    my ( $self, $action, $service, $service_id ) = @_;
    $service    = undef if !defined $service    || !length $service;
    $service_id = undef if !defined $service_id || !length $service_id;
    if ( defined $service_id && !defined $service ) {
        croak 'service_id requires service';
    }
    return $self->_path(
        '{action}{/service}{/service_id}',
        action     => $action,
        service    => $service,
        service_id => $service_id,
    );
}

1;

__END__

=pod

=head1 SYNOPSIS

    my $ha = $opn->hasync;

    my $settings = $ha->get;

    $ha->start('openvpn', 'server-1');

=head1 DESCRIPTION

High availability synchronization.

=head1 METHODS

=head2 get

    my $settings = $ha->get;

Returns HA sync settings.

=head2 set_settings

    my $result = $ha->set_settings($data);

Updates HA sync settings.

=head2 reconfigure

    my $result = $ha->reconfigure;

Reconfigures HA sync.

=head2 version

    my $version = $ha->version;

Returns the HA sync version.

=head2 services

    my $services = $ha->services;

Lists HA sync services.

=head2 start

    my $result = $ha->start;
    my $result = $ha->start($service, $service_id);

Starts HA sync on the remote node.  C<$service> and C<$service_id> are
optional.  C<$service_id> requires C<$service>.

=head2 stop

    my $result = $ha->stop;
    my $result = $ha->stop($service, $service_id);

Stops HA sync on the remote node.  C<$service> and C<$service_id> are
optional.  C<$service_id> requires C<$service>.

=head2 restart

    my $result = $ha->restart;
    my $result = $ha->restart($service, $service_id);

Restarts HA sync on the remote node.  C<$service> and C<$service_id> are
optional.  C<$service_id> requires C<$service>.

=head2 restart_all

    my $result = $ha->restart_all;
    my $result = $ha->restart_all($service, $service_id);

Restarts all HA sync services on the remote node.  C<$service> and
C<$service_id> are optional.  C<$service_id> requires C<$service>.

=head2 client

    my $http_client = $ha->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense>,
L<WebService::OPNsense::Role::APIPath>

=cut
