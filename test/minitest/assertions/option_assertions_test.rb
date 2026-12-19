# typed: true
# frozen_string_literal: true

require "test_helper"

class OptionAssertionsTest < Minitest::Test
  def setup
    @some = Typed::Some.new("Test Payload")
    @none = Typed::None.new
  end

  def test_some_assertions
    assert_some(@some)
    refute_some(@none)
  end

  def test_none_assertions
    assert_none(@none)
    refute_none(@some)
  end

  def test_payload_assertions
    assert_some_payload("Test Payload", @some)
    refute_some_payload("Payload", @some)
  end

  def test_nil_payload_assertions
    assert_some_payload(nil, Typed::Some.new(nil))
    refute_some_payload(nil, @some)
  end

  def test_assertions_fail_on_the_wrong_variant
    assert_match(/Expected .*None/, assert_raises(Minitest::Assertion) { assert_some(@none) }.message)
    assert_match(/Expected .*Some/, assert_raises(Minitest::Assertion) { assert_none(@some) }.message)
    assert_raises(Minitest::Assertion) { refute_some(@some) }
    assert_raises(Minitest::Assertion) { refute_none(@none) }
    assert_raises(Minitest::Assertion) { assert_some_payload("Test Payload", @none) }
    assert_raises(Minitest::Assertion) { refute_some_payload("Payload", @none) }
  end

  def test_payload_assertions_fail_on_a_mismatch
    assert_raises(Minitest::Assertion) { assert_some_payload("Other", @some) }
    assert_raises(Minitest::Assertion) { refute_some_payload("Test Payload", @some) }
    assert_raises(Minitest::Assertion) { assert_some_payload(nil, @some, "custom") }
  end

  def test_every_assertion_accepts_a_custom_message
    {
      -> { assert_some(@none, "custom") } => "custom",
      -> { assert_none(@some, "custom") } => "custom",
      -> { refute_some(@some, "custom") } => "custom",
      -> { refute_none(@none, "custom") } => "custom",
      -> { assert_some_payload("Other", @some, "custom") } => "custom",
      -> { refute_some_payload("Test Payload", @some, "custom") } => "custom",
      -> { assert_some_payload("Test Payload", @none, "custom") } => "custom"
    }.each do |assertion, message|
      assert_includes(assert_raises(Minitest::Assertion, &assertion).message, message)
    end
  end

  def test_payload_assertions_do_not_take_the_names_sorbet_result_defines
    refute_includes(Minitest::Assertions.instance_methods, :assert_payload)
    refute_includes(Minitest::Assertions.instance_methods, :refute_payload)
  end
end
