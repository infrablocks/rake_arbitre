# frozen_string_literal: true

require 'rake_arbitre/version'
require 'rake_arbitre/exceptions'
require 'rake_arbitre/arbitre'
require 'rake_arbitre/tasks'
require 'rake_arbitre/task_sets'

module RakeArbitre
  def self.define_installation_tasks(opts = {})
    RakeArbitre::TaskSets::Arbitre.define(opts)
  end

  def self.define_lint_task(opts = {}, &)
    RakeArbitre::Tasks::Lint.define(opts, &)
  end
end
