# Typed::Option, Typed::Some and Typed::None

A simple, strongly-typed option monad for modeling values that may be missing, the companion to [sorbet-result](https://github.com/maxveldink/sorbet-result). Helps you avoid `nil` errors, all the while boosting your confidence with Sorbet static checks.


## Installation

Install the gem and add to the application's Gemfile by executing:

    $ bundle add sorbet-option

If bundler is not being used to manage dependencies, install the gem by executing:

    $ gem install sorbet-option

> **Unreleased:** the published `0.1.0` has only `Some`, `None`, `some?`, `none?`, `payload` and `payload_or`. The chaining methods, shorthands, equality, freezing and Minitest assertions below are unreleased; to try them, point your Gemfile at this repository, for example `gem "sorbet-option", github: "maxveldink/sorbet-option"`.

## Usage

### Getting Started

An option is either a `Typed::Some`, holding a payload, or a `Typed::None`, holding nothing. Return a `Typed::Option` from a method that may have no value to give, instead of returning `nil`.

`Typed::Option` is powered by Sorbet's generics, so you specify the payload type as `Typed::Option[Payload]`. `Typed::Some.new` is a generic method that infers its payload type from its argument, and `Typed::None` has no payload type to infer.

```ruby
sig { params(user_id: Integer).returns(Typed::Option[String]) }
def find_nickname(user_id)
  # Nothing found
  return Typed::None.new if user_id.zero?

  # Found one!
  Typed::Some.new("Max") # => Typed::Some[String]
end
```

`Typed.Some(payload)` and `Typed.None` are shorthands for `Typed::Some.new(payload)` and `Typed::None.new`.

```ruby
Typed.Some("Max") # => Typed::Some[String]
Typed.None # => Typed::None
```

*Note:* The generic payload type is erased at runtime, so you won't get a type error at runtime if you violate it. It helps you statically, so be sure to run `srb tc` on your project.

Another part of your program can depend on _only_ a `Typed::Some`.

```ruby
sig { params(nickname: Typed::Some[String]).void }
def greet(nickname)
  nickname.payload # => String
end
```

Both variants share a few methods.

```ruby
option = find_nickname(1)

option.some? # => true for a Some, false for a None
option.none? # => true for a None, false for a Some
option.payload # => the payload for a Some, raises Typed::NoPayloadOnNoneError for a None
option.payload_or("fallback") # => the payload for a Some, the given value for a None

# `some?` reports the variant but does not narrow it for Sorbet.
if option.is_a?(Typed::Some)
  T.assert_type!(option.payload, String)
end
```

`some?` and `none?` report the variant, but neither narrows the type for Sorbet. Use `is_a?` when you need the payload: a known `Typed::Option[String]` keeps its `String` payload after narrowing.

If the value itself is unknown, narrowing it to `Typed::Some` cannot tell Sorbet what it contains. Its payload is `T.anything`, so check the payload before calling type-specific methods:

```ruby
sig { params(value: Object).void }
def print_if_string(value)
  if value.is_a?(Typed::Some)
    payload = value.payload
    puts payload.upcase if String === payload
  end
end
```

For exhaustive handling, use `case` and `T.absurd`:

```ruby
case option
when Typed::Some
  puts option.payload
when Typed::None
  puts "No nickname"
else
  T.absurd(option)
end
```

### Chaining

Use `#and_then` to run a method that returns another `Typed::Option` on the payload of a `Typed::Some`. A `Typed::None` is returned as is, and the block is not run.

```ruby
# find_user: Typed::Option[User]
# find_address: User -> Typed::Option[Address]
address = find_user(user_id)
  .and_then { |user| find_address(user) } # this block only runs if find_user returns a Typed::Some

# The type of `address` is Typed::Option[Address]
```

The block of `#and_then` must return a `Typed::Option`. If it returns a plain value, Sorbet reports it statically, and `Typed::Some#and_then` raises `TypeError` at runtime, even when signature checking is off. Use `#map` for a plain value.

`#map` transforms the payload of a `Typed::Some`, and wraps the block's value in a new `Typed::Some`. A `Typed::None` is returned as is.

```ruby
nickname = find_user(user_id)
  .map { |user| user.nickname } # => Typed::Option[String]
```

Use `#on_none` to take an action only when there is no value, such as logging. It runs its block on a `Typed::None`, never on a `Typed::Some`, and returns the option it was called on, so the chain continues.

```ruby
find_user(user_id)
  .on_none { puts "No user found" }
  .map { |user| user.nickname }
```

### Runtime checks

Every method signature in this gem is marked `.checked(:tests)`, so Sorbet only verifies those signatures at runtime when you opt in. To check signatures in your own test suite, add this to your test helper, before any of these signatures run:

```ruby
T::Configuration.enable_checking_for_sigs_marked_checked_tests
```

Sorbet rejects this setting process-wide once a `.checked(:tests)` signature has already been called, so set it at boot.

### Equality, hashing and freezing

`Typed::Some` and `Typed::None` can be used as `Hash` keys, in a `Set` and with `uniq`. Two `Typed::Some`s are `==` when their payloads are `==`, and `eql?` when their payloads are `eql?`, following Ruby's own key equality. So `Typed::Some.new(1) == Typed::Some.new(1.0)`, but the two are separate keys, just as `1` and `1.0` are. Every `Typed::None` equals every other `Typed::None`, and a `Typed::Some` never equals a `Typed::None`, not even `Typed::Some.new(nil)`.

Options are frozen when created, so setting an instance variable raises `FrozenError`. Freezing is shallow: if the payload is a mutable array, string or hash, changing it after using the option as a `Hash` key or `Set` member can break that lookup.

### Testing

We ship with a few Minitest assertions that can be used to easily verify Options.

```ruby
# test_helper.rb

require "minitest/option_assertions"
# Add the same require to `sorbet/tapioca/require.rb`, then regenerate the
# sorbet-option RBI with `bin/tapioca gem sorbet-option` (or regenerate all gem RBIs).

# *_test.rb

some = Typed::Some.new("Test Payload")
none = Typed::None.new

assert_some(some)
assert_none(none)
assert_some_payload("Test Payload", some)

# We also have the `refute_*` counterparts
```

The payload assertions are named `assert_some_payload` and `refute_some_payload`, so you can load `minitest/option_assertions` and `minitest/result_assertions` together: sorbet-result's `assert_payload` and `refute_payload` live in the same `Minitest::Assertions` module.

## Why use Options?

Ruby methods usually signal "nothing to give" with `nil`. That is easy to forget: a `nil` slips through until some later call fails with `NoMethodError`, far from where the value went missing. A signature like `T.nilable(String)` helps: Sorbet can reject an unsafe dereference at every typed caller. But `nil` carries no behavior of its own, so each caller has to write its own `nil` check or chain by hand.

```ruby
sig { params(user_id: Integer).returns(T.nilable(User)) }
def find_user(user_id)
  # ...
end

find_user(1).address.city # NoMethodError when there is no user
```

A `Typed::Option` makes the missing value part of the normal flow. The caller has to decide what happens on a `Typed::None`, and can chain the steps that depend on a value without a `nil` check between each one.

```ruby
sig { params(user_id: Integer).returns(Typed::Option[User]) }
def find_user(user_id)
  # ...
end

city = find_user(1)
  .and_then { |user| find_address(user) }
  .map { |address| address.city }
  .payload_or("Unknown") # => String
```

An option also tells a missing value apart from a present `nil`: `Typed::Some.new(nil)` is a value that happens to be `nil`, while `Typed::None` is no value at all. If you also need to explain _why_ a value is missing, use a `Typed::Result` from [sorbet-result](https://github.com/maxveldink/sorbet-result).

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
