# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com)
and this project adheres to
[Semantic Versioning](http://semver.org/spec/v2.0.0.html).

## Unreleased

### Added

* `RakeArbitre.define_installation_tasks`, which fetches a pinned release of
  arbitre.
* `RakeArbitre.define_lint_task`, which runs arbitre over the workflows and
  Dependabot configuration of a repository.
* `RakeArbitre::Arbitre`, for running arbitre and reading its exported facts
  from Ruby.
