# frozen_string_literal: true

require 'spec_helper'

describe RakeArbitre::TaskSets::Arbitre do
  include_context 'rake'

  it 'adds the tasks which fetch arbitre' do
    described_class.define

    expect(Rake.application)
      .to(have_tasks_defined(
            %w[arbitre:clean arbitre:download arbitre:extract
               arbitre:fetch arbitre:ensure]
          ))
  end

  it 'uses the given namespace' do
    described_class.define(namespace: :linter)

    expect(Rake.application).to(have_task_defined('linter:ensure'))
  end

  it 'fetches arbitre 3.0.0 by default' do
    described_class.define

    expect(Rake::Task['arbitre:ensure'].creator.version).to(eq('3.0.0'))
  end

  it 'uses the given version of arbitre' do
    described_class.define(version: '3.1.0')

    expect(Rake::Task['arbitre:ensure'].creator.version).to(eq('3.1.0'))
  end

  it 'vendors arbitre in the current directory by default' do
    described_class.define

    expect(Rake::Task['arbitre:ensure'].creator.path)
      .to(eq(File.join(Dir.pwd, 'vendor', 'arbitre')))
  end

  it 'uses the given path' do
    described_class.define(path: 'tools/arbitre')

    expect(Rake::Task['arbitre:ensure'].creator.path)
      .to(eq('tools/arbitre'))
  end

  it 'exposes the binary it fetches' do
    task_set = described_class.define(path: 'tools/arbitre')

    expect(task_set.binary).to(eq('tools/arbitre/bin/arbitre'))
  end

  it 'downloads the release of arbitre for the platform' do
    described_class.define

    download = Rake::Task['arbitre:download'].creator

    expect([download.uri_template, download.file_name_template, download.type])
      .to(eq(['https://github.com/jdx/arbitre/releases/download/' \
              'v<%= @version %>/arbitre_<%= @version %>_' \
              '<%= @platform_os_name %>_<%= @platform_cpu_name %><%= @ext %>',
              'arbitre<%= @ext %>',
              :tar_gz]))
  end

  it 'fetches arbitre when it is not there' do
    Dir.mktmpdir do |path|
      described_class.define(path:)

      needs_fetch = Rake::Task['arbitre:ensure'].creator.needs_fetch

      expect(needs_fetch.call(nil)).to(be(true))
    end
  end

  it 'fetches arbitre when another version is there' do
    Dir.mktmpdir do |path|
      FakeArbitre.new(File.join(path, 'bin'), facts: {}, version: '2.9.0')
      described_class.define(path:, version: '3.0.0')

      needs_fetch = Rake::Task['arbitre:ensure'].creator.needs_fetch

      expect(needs_fetch.call(nil)).to(be(true))
    end
  end

  it 'does not fetch arbitre when the version is there already' do
    Dir.mktmpdir do |path|
      FakeArbitre.new(File.join(path, 'bin'), facts: {}, version: '3.0.0')
      described_class.define(path:, version: '3.0.0')

      needs_fetch = Rake::Task['arbitre:ensure'].creator.needs_fetch

      expect(needs_fetch.call(nil)).to(be(false))
    end
  end
end
