# frozen_string_literal: true

require 'spec_helper'

describe 'librenms::fetch' do
  let(:facts) { { os: { name: 'Debian', distro: { codename: 'bookworm' } } } }
  let(:title) { 'memcached' }

  it { is_expected.to contain_file('/etc/snmp/memcached').with_source('puppet:///modules/librenms/scripts/memcached') }

  context 'with remote agents' do
    let(:pre_condition) { "class { 'librenms': use_local_agents => false }" }

    it { is_expected.to contain_remote_file('/etc/snmp/memcached') }
  end
end
