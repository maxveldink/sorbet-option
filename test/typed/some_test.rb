# typed: true
# frozen_string_literal: true

require "test_helper"

class SomeTest < Minitest::Test
  def setup
    @some = Typed::Some.new("Testing")
  end

  def test_it_is_some
    assert_predicate @some, :some?
  end

  def test_it_is_not_none
    refute_predicate @some, :none?
  end

  def test_payload_returns_payload
    assert_equal "Testing", @some.payload
  end

  def test_payload_or_returns_payload
    assert_equal("Testing", @some.payload_or(2))
  end

  def test_shorthand_builds_a_some
    assert_equal(@some, Typed.Some("Testing"))
    assert_instance_of(Typed::Some, Typed.Some(nil))
  end

  def test_and_then_returns_the_blocks_option
    assert_equal(Typed::Some.new(7), @some.and_then { |payload| Typed::Some.new(payload.length) })
    assert_equal(Typed::None.new, @some.and_then { |_payload| Typed::None.new })
  end

  def test_and_then_rejects_a_plain_value
    error = assert_raises(TypeError) { T.unsafe(@some).and_then { |payload| payload.length } }

    assert_includes(error.message, "Integer")
    assert_includes(error.message, "#map")
  end

  def test_map_wraps_the_blocks_value_in_some
    assert_equal(Typed::Some.new(7), @some.map { |payload| payload.length })
    assert_equal(Typed::Some.new(nil), @some.map { |_payload| nil })
    assert_equal(Typed::Some.new(Typed::None.new), @some.map { |_payload| Typed::None.new })
  end

  def test_on_none_skips_the_block_and_returns_the_receiver
    assert_same(@some, @some.on_none { raise "Ran on_none block on Some" })
  end

  def test_equals_works
    assert_equal(@some, Typed::Some.new("Testing"))
    refute_equal(@some, Typed::Some.new("Other"))
    refute_equal(@some, Typed::None.new)
    refute_equal(@some, "Testing")
  end

  def test_nil_payloads_are_equal_and_distinct_from_none
    assert_equal(Typed::Some.new(nil), Typed::Some.new(nil))
    refute_equal(Typed::Some.new(nil), Typed::None.new)
  end

  def test_eql_matches_equal_options
    assert_operator(@some, :eql?, Typed::Some.new("Testing"))
    refute_operator(@some, :eql?, Typed::Some.new("Other"))
    refute_operator(@some, :eql?, Typed::None.new)
  end

  def test_equal_options_share_a_hash
    assert_equal(@some.hash, Typed::Some.new("Testing").hash)
  end

  def test_uniq_collapses_equal_options
    options = [Typed::Some.new("x"), Typed::Some.new("x"), Typed::Some.new("y"), Typed::None.new, Typed::None.new]

    assert_equal([Typed::Some.new("x"), Typed::Some.new("y"), Typed::None.new], options.uniq)
  end

  def test_equality_follows_the_payloads_but_keys_follow_eql
    assert_equal(Typed::Some.new(1), Typed::Some.new(1.0))
    assert_equal(2, [Typed::Some.new(1), Typed::Some.new(1.0)].uniq.size)
  end

  def test_works_as_hash_key_and_in_a_set
    assert_equal(:found, {Typed::Some.new("x") => :found}[Typed::Some.new("x")])
    assert_equal(1, Set.new([Typed::Some.new("x"), Typed::Some.new("x")]).size)
  end

  def test_is_frozen
    assert_predicate(@some, :frozen?)
    assert_raises(FrozenError) { @some.instance_variable_set(:@payload, "Other") }
    assert_equal("Testing", @some.payload)
  end

  def test_signatures_are_checked_in_tests
    assert_raises(TypeError) { T.unsafe(@some).on_none }
    assert_raises(TypeError) { T.unsafe(@some).map }
  end
end
