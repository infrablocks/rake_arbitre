# frozen_string_literal: true

module RakeArbitre
  module Exceptions
    class ExecutionFailed < StandardError; end
    class LintFailed < StandardError; end
  end
end
