# Munin runs as a LibreNMS agent local check.
class librenms::applications::munin (
  Boolean $enabled = true,
) inherits librenms::params {
    $local_dir = '/usr/lib/check_mk_agent/local'
    $plugin_dir = '/usr/share/munin/munin-scripts'

    if $enabled {
        ensure_resource('file', ['/usr/lib/check_mk_agent', $local_dir, '/usr/share/munin'], {
            'ensure' => 'directory',
        })

        file { $plugin_dir:
            ensure => directory,
            owner  => 'root',
            group  => 'root',
            mode   => '0755',
        }

        File[$local_dir, $plugin_dir] -> Librenms::Fetch['munin']
    }

    librenms::fetch { 'munin':
        use        => $enabled,
        target_dir => $local_dir,
        base_url   => 'https://raw.githubusercontent.com/librenms/librenms-agent/master/agent-local',
    }
}
