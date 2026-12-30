#!/bin/false
# ABSTRACT: OpenVPN export controller
# PODNAME: WebService::OPNsense::OpenVPN::Export
use strictures 2;

package WebService::OPNsense::OpenVPN::Export;

use Carp qw( croak );
use Moo;
use namespace::clean;

has client => ( is => 'ro', required => 1 );

sub _api_path {
    return '/api/openvpn/export';
}

with 'WebService::OPNsense::Role::APIPath';

sub providers {
    my ($self) = @_;
    my $uri = $self->_path('providers');

    return $self->client->get($uri);
}

sub templates {
    my ($self) = @_;
    my $uri = $self->_path('templates');

    return $self->client->get($uri);
}

sub accounts {
    my ( $self, $vpnid ) = @_;
    my $uri = $self->_path( 'accounts{/vpnid}', vpnid => $vpnid );

    return $self->client->get(
        $uri,
    );
}

sub download {
    my ( $self, $vpnid, $certref, $download_data ) = @_;
    _require_vpnid( 'download', $vpnid );
    my $uri = $self->_path(
        'download/{vpnid}{/certref}',
        certref => $certref,
        vpnid   => $vpnid,
    );

    return $self->client->post(
        $uri,
        $download_data,
    );
}

sub store_presets {
    my ( $self, $vpnid, $presets_data ) = @_;
    _require_vpnid( 'store_presets', $vpnid );
    my $uri = $self->_path( 'storePresets/{vpnid}', vpnid => $vpnid );

    return $self->client->post(
        $uri,
        $presets_data,
    );
}

sub validate_presets {
    my ( $self, $vpnid, $presets_data ) = @_;
    _require_vpnid( 'validate_presets', $vpnid );
    my $uri = $self->_path( 'validatePresets/{vpnid}', vpnid => $vpnid );

    return $self->client->post(
        $uri,
        $presets_data,
    );
}

sub _require_vpnid {
    my ( $method, $vpnid ) = @_;
    if ( !defined $vpnid || !length $vpnid ) {
        croak "$method requires the vpnid parameter";
    }
    return;
}

1;

__END__

=pod

=head1 SYNOPSIS

    my $export = $opn->openvpn_export;

    my $providers = $export->providers;
    my $templates = $export->templates;
    my $accounts = $export->accounts($vpnid);
    my $config   = $export->download($vpnid);

=head1 DESCRIPTION

Exports OpenVPN client configurations and manages
export presets.

=head1 METHODS

=head2 providers

    my $providers = $export->providers;

Returns a list of available providers for export.

=head2 templates

    my $templates = $export->templates;

Returns a list of available export templates.

=head2 accounts

    my $accounts = $export->accounts;
    my $accounts = $export->accounts($vpnid);

Returns accounts for export.  Optionally filter by VPN instance ID.

=head2 download

    my $data = $export->download($vpnid);
    my $data = $export->download( $vpnid, $certref, $download_data );

Downloads an OpenVPN client configuration.  C<$certref> is optional.
The API reads the body key C<openvpn_export> when C<$download_data>
contains it.  Throws if C<$vpnid> is missing.

=head2 store_presets

    my $result = $export->store_presets( $vpnid, $presets_data );

Stores export presets for one VPN instance.  The API reads the body
key C<openvpn_export>.  Throws if C<$vpnid> is missing.

=head2 validate_presets

    my $result = $export->validate_presets( $vpnid, $presets_data );

Validates export presets for one VPN instance.  The API reads the body
key C<openvpn_export>.  Throws if C<$vpnid> is missing.

=head2 client

    my $http_client = $export->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense::Role::APIPath>

=cut
