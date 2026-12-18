# frozen_string_literal: true

require 'rake_dependencies'

require_relative '../arbitre'

module RakeArbitre
  module TaskSets
    class Arbitre
      VERSION = '3.0.0'
      PLATFORM_CPU_NAMES = {
        x86_64: 'amd64',
        x64: 'amd64',
        x86: '386',
        arm64: 'arm64',
        aarch64: 'arm64'
      }.freeze

      def self.define(...)
        new(...).define_on(Rake.application)
      end

      attr_reader :delegate

      def initialize(opts = {})
        @opts = opts
        @delegate = RakeDependencies::TaskSets::All.new(
          namespace: opts[:namespace] || :arbitre, dependency: 'arbitre',
          version:, path:, type: :tar_gz,
          platform_cpu_names: PLATFORM_CPU_NAMES,
          uri_template:, file_name_template: 'arbitre<%= @ext %>',
          needs_fetch: ->(_) { !present? }
        )
      end

      def define_on(application)
        @delegate.define_on(application)
        self
      end

      def binary
        File.join(path, 'bin', 'arbitre')
      end

      private

      def present?
        File.exist?(binary) &&
          RakeArbitre::Arbitre.new(binary:).version == version
      end

      def uri_template
        'https://github.com/jdx/arbitre/releases/download/' \
          'v<%= @version %>/arbitre_<%= @version %>_' \
          '<%= @platform_os_name %>_<%= @platform_cpu_name %><%= @ext %>'
      end

      def version
        @opts[:version] || VERSION
      end

      def path
        @opts[:path] || File.join(Dir.pwd, 'vendor', 'arbitre')
      end
    end
  end
end
