# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-20

### Added

- Add `Typed::Option#and_then` and `#map` for chaining. `and_then` returns its block's `Option`, and raises `TypeError` if the block returns anything else; `map` wraps its block's value in a `Typed::Some`. `Typed::None` returns itself from both.
- Add `Typed::Option#on_none`, which runs its block only on a `Typed::None` and returns the receiver.
- Add the `Typed.Some(payload)` and `Typed.None` shorthands.
- Add Minitest assertions in `minitest/option_assertions`: `assert_some`, `assert_none`, `refute_some`, `refute_none`, `assert_some_payload` and `refute_some_payload`. The payload assertions are named so they can load beside sorbet-result's `assert_payload` and `refute_payload`.

### Changed

- **BREAKING:** `Typed::Some` is covariant. An unknown Some payload is `T.anything` and must be narrowed before type-specific calls.
- Document the public API for Sorbet hover and expand the narrowing guide.
- **BREAKING:** `Typed::Some` is `==` to another `Typed::Some` with an `==` payload and `eql?` with an `eql?` payload, `hash` follows the payload, and every `Typed::None` equals every other `Typed::None`. Options that were previously distinct now collapse in `uniq`, `Hash` keys and `Set`s.
- **BREAKING:** `Typed::Some` and `Typed::None` are frozen when created, so mutating an instance raises `FrozenError`.
- **BREAKING:** Every method signature is `.checked(:tests)`, so signatures are verified at runtime only when `T::Configuration.enable_checking_for_sigs_marked_checked_tests` is set, for example in a test helper.
- Require Ruby >= 4.0 and sorbet-runtime ~> 0.6; update the development toolchain, CI, and gem packaging to match sorbet-result.

## [0.1.0] - 2024-01-30

## Added

- Add initial sealed `Option` generic with `Some` and `None` children.
