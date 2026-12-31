#!/bin/false
# ABSTRACT: Kea DHCPv4 leases controller
# PODNAME: WebService::OPNsense::Kea::Leases4
use strictures 2;

package WebService::OPNsense::Kea::Leases4;

use Moo;
use URI::Escape qw( uri_escape_utf8 );
use namespace::clean;    # must be last

has client => ( is => 'ro', required => 1 );

sub del_lease {
    my ( $self, $ips ) = @_;
    my $path = '/api/kea/leases4/delLease';
    if ( defined $ips ) {
        my $encoded = uri_escape_utf8($ips);
        $path .= "/$encoded";
    }
    return $self->client->post($path);
}

sub search {
    my ( $self, %params ) = @_;
    return $self->client->get( '/api/kea/leases4/search', \%params );
}

1;

__END__

=pod

=head1 SYNOPSIS

    my $leases = $opn->kea_leases4;

    my $results = $leases->search(current => 1, rowCount => 50);

    $leases->del_lease;
    $leases->del_lease('192.0.2.10');

=head1 DESCRIPTION

Manages Kea DHCPv4 leases.

=head1 METHODS

=head2 del_lease

    my $result = $leases->del_lease;
    my $result = $leases->del_lease($ips);

Deletes one or more DHCPv4 leases.  C<$ips> is an optional IP address or
comma-separated list of IPv4 addresses.

=head2 search

    my $results = $leases->search(%params);

Searches for DHCPv4 leases.  Returns the raw API response hashref.

=head2 client

    my $http_client = $leases->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense>

=cut
