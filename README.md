# Typed::Option, Typed::Some and Typed::None



## Installation

Install the gem and add to the application's Gemfile by executing:

    $ bundle add sorbet-option

If bundler is not being used to manage dependencies, install the gem by executing:

    $ gem install sorbet-option

## Usage

### Getting Started

### Chaining

## Why use Options?

## Requirements

- Development Ruby `4.0.10`, managed with `mise` (`mise.toml` and `.ruby-version`)
- Consumer gem minimum is Ruby `>= 4.0` (`sorbet-option.gemspec`; `.standard.yml` targets Ruby `4.0`)
- Run commands via `mise x -- bundle exec <cmd>`

## Development

After checking out the repository, run `mise x -- bin/setup` to install dependencies. Run the quality checks with:

```sh
mise x -- bundle exec rake standard   # Lint / formatting (StandardRB)
mise x -- bundle exec rake sorbet     # Sorbet type checking (srb tc)
mise x -- bundle exec rake test       # Minitest suite
mise x -- bundle exec rake compiler   # Type checker failure/success tests
mise x -- bin/tapioca gem --verify    # Verify generated RBIs
```

To install this gem onto your local machine, run `mise x -- bundle exec rake install`.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/maxveldink/sorbet-option. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/maxveldink/sorbet-option/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in this project's codebase, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/maxveldink/sorbet-option/blob/main/CODE_OF_CONDUCT.md).

## Sponsorships

I love creating in the open. If you find this or any other [maxveld.ink](https://maxveld.ink) content useful, please consider sponsoring me on [GitHub](https://github.com/sponsors/maxveldink).
