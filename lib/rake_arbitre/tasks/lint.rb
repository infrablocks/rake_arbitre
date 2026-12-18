# frozen_string_literal: true

require 'rake_factory'

require_relative '../arbitre'
require_relative '../exceptions'

module RakeArbitre
  module Tasks
    class Lint < RakeFactory::Task
      default_name :lint
      default_description(
        'Lint the GitHub Actions workflows and Dependabot configuration ' \
        'with arbitre'
      )
      default_prerequisites(RakeFactory::DynamicValue.new do |t|
        [t.ensure_task_name]
      end)

      parameter :binary,
                default: File.join('vendor', 'arbitre', 'bin', 'arbitre')
      parameter :directory, default: '.'
      parameter :config_file
      parameter :arguments, default: []

      parameter :ensure_task_name, default: 'arbitre:ensure'

      action do |t|
        arbitre = Arbitre.new(binary: t.binary, directory: t.directory)
        clean = arbitre.lint(config_file: t.config_file,
                             arguments: t.arguments)

        raise Exceptions::LintFailed, 'arbitre reported findings' unless clean
      end
    end
  end
end
