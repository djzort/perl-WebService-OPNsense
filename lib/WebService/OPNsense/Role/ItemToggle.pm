#!/bin/false
# ABSTRACT: Role for the item toggle method
# PODNAME: WebService::OPNsense::Role::ItemToggle
use strictures 2;

package WebService::OPNsense::Role::ItemToggle;

use Moo::Role;
use WebService::OPNsense::Normalize qw( validate_uuid );
use namespace::clean;

with 'WebService::OPNsense::Role::APIPath';

sub toggle_item {
    my ( $self, $uuid, $enabled ) = @_;
    validate_uuid($uuid);
    my $uri = $self->_path( 'toggleItem/{uuid}{/enabled}', uuid => $uuid, enabled => $enabled );

    return $self->client->post(
        $uri,
    );
}

1;

__END__

=pod

=head1 DESCRIPTION

Provides C<toggle_item> for controllers whose API exposes C<toggleItem>.
All methods in this section are called on the consuming object, not on the
role directly.

Consumed by L<WebService::OPNsense::Firewall::Alias>.

=head1 PROVIDED METHODS

=head2 toggle_item

    my $result = $ctrl->toggle_item( $uuid, $enabled );

Enables or disables an item.  Throws if C<$uuid> is not a valid UUID.

=head2 client

    my $http_client = $ctrl->client;

Returns the underlying HTTP client object used for API requests.

=head1 SEE ALSO

L<WebService::OPNsense::Role::APIPath>

=cut
