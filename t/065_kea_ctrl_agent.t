#!perl
use strictures 2;

use Test2::V1 qw( ok subtest done_testing );

BEGIN { $WebService::OPNsense::VERSION = '0.001' }
use WebService::OPNsense ();

my $SOURCE = 'lib/WebService/OPNsense/Kea/CtrlAgent.pm';

subtest 'Kea control agent is not in the client' => sub {
    ok( !-f $SOURCE, 'source file is gone' );
    ok(
        !WebService::OPNsense->can('kea_ctrl_agent'),
        'no accessor',
    );
};

done_testing;
