#!/bin/false
# ABSTRACT: Captive portal service controller
# PODNAME: WebService::OPNsense::CaptivePortal::Service
use strictures 2;

package WebService::OPNsense::CaptivePortal::Service;

use Moo;
use namespace::clean;

has client => ( is => 'ro', required => 1 );

sub _api_path {
    return '/api/captiveportal/service';
}

with 'WebService::OPNsense::Role::Service';

1;

__END__

=pod

=head1 SYNOPSIS

    my $cp_service = $opn->captiveportal_service;

    my $status = $cp_service->status;

=head1 DESCRIPTION

Controls the captive portal service.

=head1 METHODS

=head2 status

    my $status = $cp_service->status;

Returns service status.

=head2 start

    my $result = $cp_service->start;

Starts the captive portal service.

=head2 stop

    my $result = $cp_service->stop;

Stops the captive portal service.

=head2 restart

    my $result = $cp_service->restart;

Restarts the captive portal service.

=head2 reconfigure

    my $result = $cp_service->reconfigure;

Reconfigures the captive portal service.

=head2 client

    my $http_client = $cp_service->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense::Role::Service>

=cut
