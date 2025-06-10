# NCLUtils.pm
package NCLUtils;
use strict;
use warnings;
use Exporter 'import';

# Export the function
our @EXPORT_OK = qw(run_ncl_with_env);

sub run_ncl_with_env {
    my ($full_cmd) = @_;
    my $ncl_env = "/home/u22/chopinsong/.local/share/mamba/envs/ncl_env";

    my $cmd = qq{
        bash -c '
        eval "\$(micromamba shell hook --shell bash)" && \
        micromamba activate $ncl_env && \
        $full_cmd && \
        micromamba deactivate
        '
    };

    system($cmd) == 0 or die "❌ Failed to run NCL command:\n$full_cmd\n";
}

1;  # Required for all Perl modules

