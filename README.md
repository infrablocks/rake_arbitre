# RakeArbitre

Rake tasks for linting GitHub Actions workflows and Dependabot configuration
with [arbitre](https://github.com/jdx/arbitre).

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'rake_arbitre'
```

And then execute:

    $ bundle

## Usage

```ruby
require 'rake_arbitre'

RakeArbitre.define_installation_tasks

namespace :arbitre do
  RakeArbitre.define_lint_task
end
```

`rake arbitre:lint` then fetches arbitre if it is not there and lints the
repository.

### define_installation_tasks

Defines `arbitre:clean`, `arbitre:download`, `arbitre:extract`,
`arbitre:fetch` and `arbitre:ensure`, which fetch the release of arbitre for
the platform. `arbitre:ensure` fetches only when the binary is missing or of
another version. It returns an object whose `binary` is the path of the
arbitre it manages.

| Name        | Description                     | Default           |
|-------------|---------------------------------|-------------------|
| `namespace` | The namespace of the tasks      | `:arbitre`        |
| `version`   | The version of arbitre to fetch | `3.0.0`           |
| `path`      | Where to keep arbitre           | `vendor/arbitre`  |

### define_lint_task

Defines `lint`, which runs arbitre and fails if it reports findings.

| Name               | Description                                                | Default                      |
|--------------------|------------------------------------------------------------|------------------------------|
| `binary`           | The arbitre to run                                         | `vendor/arbitre/bin/arbitre` |
| `directory`        | The repository to lint                                     | `.`                          |
| `config_file`      | A configuration file to use in place of the repository's   | none                         |
| `arguments`        | Further arguments for arbitre, such as `['--strict-exit']` | `[]`                         |
| `ensure_task_name` | The task which makes sure arbitre is present               | `arbitre:ensure`             |

### RakeArbitre::Arbitre

For checks of your own, `RakeArbitre::Arbitre.new(binary:, directory:)` runs
arbitre directly: `lint` returns whether the workflows are clean, and `facts`
returns what `arbitre --export-facts` prints (events, permissions,
concurrency, jobs and steps) as a hash.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then,
run `./go` to run the checks and the tests.

## Contributing

Bug reports and pull requests are welcome on GitHub at
https://github.com/infrablocks/rake_arbitre. This project is intended to be a
safe, welcoming space for collaboration, and contributors are expected to
adhere to the [Contributor Covenant](http://contributor-covenant.org) code of
conduct.

## License

The gem is available as open source under the terms of the
[MIT License](http://opensource.org/licenses/MIT).
