# frozen_string_literal: true

require 'spec_helper'

describe RakeArbitre::Tasks::Lint do
  include_context 'rake'

  let(:directory) { File.realpath(Dir.mktmpdir) }

  after { FileUtils.rm_rf(directory) }

  def define_task(opts = {}, &block)
    namespace :arbitre do
      described_class.define(opts, &block)
    end
  end

  def fake_arbitre(**)
    FakeArbitre.new(
      directory, facts: { 'workflows' => [] }, quiet: true, **
    )
  end

  def lint_with(arbitre, opts = {})
    define_task({ binary: arbitre.binary, directory:,
                  prerequisites: [] }.merge(opts))

    Rake::Task['arbitre:lint'].invoke
  end

  it 'adds a lint task in the namespace in which it is created' do
    define_task

    expect(Rake.application).to(have_task_defined('arbitre:lint'))
  end

  it 'gives the lint task a description' do
    define_task

    expect(Rake::Task['arbitre:lint'].full_comment)
      .to(eq('Lint the GitHub Actions workflows and Dependabot ' \
             'configuration with arbitre'))
  end

  it 'ensures arbitre is present first' do
    define_task

    expect(Rake::Task['arbitre:lint'].prerequisites)
      .to(eq(['arbitre:ensure']))
  end

  it 'depends on the given ensure task' do
    define_task(ensure_task_name: 'tools:arbitre:ensure')

    expect(Rake::Task['arbitre:lint'].prerequisites)
      .to(eq(['tools:arbitre:ensure']))
  end

  it 'uses the vendored arbitre in the current directory by default' do
    define_task

    task = Rake::Task['arbitre:lint'].creator

    expect([task.binary, task.directory])
      .to(eq([File.join('vendor', 'arbitre', 'bin', 'arbitre'), '.']))
  end

  it 'lets arbitre find the configuration of the repository by default' do
    arbitre = fake_arbitre

    lint_with(arbitre)

    expect(arbitre.calls.first)
      .to(eq('directory' => directory, 'args' => []))
  end

  it 'passes the given configuration file and arguments' do
    arbitre = fake_arbitre

    lint_with(arbitre, config_file: '/some/arbitre.yaml',
                       arguments: ['--strict-exit', '--no-online'])

    expect(arbitre.calls.first['args'])
      .to(eq(['--config-file', '/some/arbitre.yaml',
              '--strict-exit', '--no-online']))
  end

  it 'fails when arbitre reports findings' do
    expect { lint_with(fake_arbitre(lint_status: 1)) }
      .to(raise_error(RakeArbitre::Exceptions::LintFailed,
                      'arbitre reported findings'))
  end
end
