# frozen_string_literal: true

require 'spec_helper'

describe RakeArbitre::Arbitre do
  let(:directory) { File.realpath(Dir.mktmpdir) }
  let(:facts) { { 'version' => 1, 'workflows' => [] } }

  after { FileUtils.rm_rf(directory) }

  def fake(**)
    FakeArbitre.new(directory, facts:, quiet: true, **)
  end

  def arbitre_for(fake)
    described_class.new(binary: fake.binary, directory:)
  end

  describe '#lint' do
    it 'runs arbitre in the directory' do
      fake = fake()

      arbitre_for(fake).lint

      expect(fake.calls).to(eq([{ 'directory' => directory, 'args' => [] }]))
    end

    it 'passes the configuration file and the arguments' do
      fake = fake()

      arbitre_for(fake)
        .lint(config_file: '/some/arbitre.yaml', arguments: ['--strict-exit'])

      expect(fake.calls.first['args'])
        .to(eq(['--config-file', '/some/arbitre.yaml', '--strict-exit']))
    end

    it 'is true when arbitre reports nothing' do
      expect(arbitre_for(fake).lint).to(be(true))
    end

    it 'is false when arbitre reports findings' do
      expect(arbitre_for(fake(lint_status: 1)).lint).to(be(false))
    end

    it 'fails when arbitre could not check the workflows' do
      expect { arbitre_for(fake(lint_status: 3)).lint }
        .to(raise_error(RakeArbitre::Exceptions::ExecutionFailed,
                        'arbitre could not check the workflows ' \
                        '(exit status 3)'))
    end

    it 'fails when arbitre is not there' do
      arbitre = described_class.new(binary: '/no/such/arbitre', directory:)

      expect { arbitre.lint }
        .to(raise_error(RakeArbitre::Exceptions::ExecutionFailed))
    end
  end

  describe '#facts' do
    it 'returns the facts arbitre exports' do
      expect(arbitre_for(fake).facts).to(eq(facts))
    end

    it 'asks arbitre to export the facts in the directory' do
      fake = fake()

      arbitre_for(fake).facts

      expect(fake.calls)
        .to(eq([{ 'directory' => directory, 'args' => ['--export-facts'] }]))
    end

    it 'fails when arbitre could not export the facts' do
      expect { arbitre_for(fake(facts_status: 3)).facts }
        .to(raise_error(RakeArbitre::Exceptions::ExecutionFailed,
                        'arbitre could not export the facts of the ' \
                        'workflows (exit status 3)'))
    end
  end
end
