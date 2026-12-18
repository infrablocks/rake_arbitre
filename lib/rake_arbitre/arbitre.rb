# frozen_string_literal: true

require 'English'
require 'json'
require 'open3'

require_relative 'exceptions'

module RakeArbitre
  class Arbitre
    FINDINGS = 1

    def initialize(binary:, directory: '.')
      @binary = binary
      @directory = directory
    end

    # True when arbitre reports nothing, false when it reports findings.
    def lint(config_file: nil, arguments: [])
      options = config_file ? ['--config-file', config_file] : []
      system(@binary, *options, *arguments, chdir: @directory)
      status = $CHILD_STATUS&.exitstatus
      return status.zero? if [0, FINDINGS].include?(status)

      raise_failed('check the workflows', status)
    end

    def facts
      output, status = Open3.capture2(@binary, '--export-facts',
                                      chdir: @directory)
      unless status.success?
        raise_failed('export the facts of the workflows', status.exitstatus)
      end

      JSON.parse(output)
    end

    def version
      output, = Open3.capture2(@binary, '--version', chdir: @directory)
      output[/\d+\.\d+\.\d+\S*/]
    end

    private

    def raise_failed(action, status)
      raise Exceptions::ExecutionFailed,
            "arbitre could not #{action} (exit status #{status.inspect})"
    end
  end
end
