# typed: true
# frozen_string_literal: true

require "test_helper"

class NoneTest < Minitest::Test
  def setup
    @none = Typed::None.new
  end

  def test_it_is_none
    assert_predicate @none, :none?
  end

  def test_it_is_not_some
    refute_predicate @none, :some?
  end

  def test_payload_raise_error
    assert_raises(Typed::NoPayloadOnNoneError) { @none.payload }
  end

  def test_payload_or_returns_fallback
    assert_equal(2, @none.payload_or(2))
  end

  def test_shorthand_builds_a_none
    assert_equal(@none, Typed.None)
    assert_instance_of(Typed::None, Typed.None)
  end

  def test_and_then_returns_the_receiver_without_running_the_block
    assert_same(@none, @none.and_then { raise "Ran and_then block on None" })
  end

  def test_map_returns_the_receiver_without_running_the_block
    assert_same(@none, @none.map { raise "Ran map block on None" })
  end

  def test_on_none_runs_the_block_and_returns_the_receiver
    calls = 0

    assert_same(@none, @none.on_none { calls += 1 })
    assert_equal(1, calls)
  end

  def test_every_none_equals_every_none
    assert_equal(@none, Typed::None.new)
    assert_operator(@none, :eql?, Typed::None.new)
    assert_equal(@none.hash, Typed::None.new.hash)
  end

  def test_none_does_not_equal_other_values
    refute_equal(@none, Typed::Some.new(nil))
    refute_equal(@none, nil)
    refute_operator(@none, :eql?, Typed::Some.new(nil))
  end

  def test_works_as_hash_key_and_in_a_set
    assert_equal(:found, {Typed::None.new => :found}[Typed::None.new])
    assert_equal(1, Set.new([Typed::None.new, Typed::None.new]).size)
  end

  def test_is_frozen
    assert_predicate(@none, :frozen?)
    assert_raises(FrozenError) { @none.instance_variable_set(:@anything, 1) }
  end
end
