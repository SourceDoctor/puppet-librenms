# frozen_string_literal: true

require 'spec_helper'

describe 'librenms::application' do
  let(:facts) { { os: { name: 'Debian', distro: { codename: 'bookworm' } } } }

  it { is_expected.not_to contain_class('librenms::applications::munin') }

  context 'with Munin selected' do
    let(:params) { { munin: true } }

    it { is_expected.to compile.with_all_deps }
    it { is_expected.to contain_file('/usr/share/munin/munin-scripts').with_ensure('directory') }
    it { is_expected.not_to contain_file('/etc/snmp/munin') }

    it 'installs the bundled check as an executable' do
      is_expected.to contain_file('/usr/lib/check_mk_agent/local/munin').with(
        ensure: 'present', mode: '0755', source: 'puppet:///modules/librenms/scripts/munin'
      )
    end

    context 'with remote agents' do
      let(:pre_condition) { "class { 'librenms': use_local_agents => false }" }

      it { is_expected.to compile.with_all_deps }

      it 'fetches the local check from the LibreNMS agent repository' do
        is_expected.to contain_remote_file('/usr/lib/check_mk_agent/local/munin').with(
          source: 'https://raw.githubusercontent.com/librenms/librenms-agent/master/agent-local/munin',
          ensure: 'present', mode: '0755'
        )
      end
    end
  end
end

describe 'librenms::applications::munin' do
  let(:facts) { { os: { name: 'Ubuntu', distro: { codename: 'jammy' } } } }
  let(:params) { { enabled: false } }

  it { is_expected.to contain_file('/usr/lib/check_mk_agent/local/munin').with_ensure('absent') }
  it { is_expected.not_to contain_file('/usr/share/munin/munin-scripts') }

  context 'with remote agents' do
    let(:pre_condition) { "class { 'librenms': use_local_agents => false }" }

    it { is_expected.to contain_remote_file('/usr/lib/check_mk_agent/local/munin').with_ensure('absent') }
  end
end
