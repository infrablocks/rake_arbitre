# frozen_string_literal: true

require 'spec_helper'

# Fetches and runs the real arbitre.
describe RakeArbitre do
  include_context 'rake'

  let(:path) { File.join(Dir.pwd, 'vendor', 'arbitre') }

  def define_tasks(opts)
    installation = described_class.define_installation_tasks(path:)
    namespace :arbitre do
      described_class.define_lint_task(
        { binary: installation.binary }.merge(opts)
      )
    end
  end

  def lint(fixture, opts = {})
    Dir.mktmpdir do |directory|
      FileUtils.cp_r("spec/fixtures/#{fixture}/.", directory)
      # arbitre looks for the root of a Git repository
      FileUtils.mkdir(File.join(directory, '.git'))
      define_tasks({ directory: }.merge(opts))

      Rake::Task['arbitre:lint'].invoke
    end
  end

  it 'passes valid workflows' do
    expect { lint('valid') }.not_to(raise_error)
  end

  it 'fails workflows with findings' do
    expect { lint('invalid') }
      .to(raise_error(RakeArbitre::Exceptions::LintFailed)
            .and(output(/\[template-injection\]/).to_stdout_from_any_process))
  end

  it 'applies the given configuration file' do
    config_file = File.expand_path('spec/fixtures/lenient.yaml')

    expect { lint('invalid', config_file:) }.not_to(raise_error)
  end
end
