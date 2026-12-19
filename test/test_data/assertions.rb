# typed: true
# frozen_string_literal: true

require "minitest/option_assertions"

class AssertionConsumer
  include Minitest::Assertions
  extend T::Sig

  sig { void }
  def check_option
    option = Typed::Some.new(1)
    T.assert_type!(assert_some(option), T::Boolean)
    T.assert_type!(assert_none(option), T::Boolean)
    T.assert_type!(assert_some_payload(1, option), T::Boolean)
    T.assert_type!(refute_some(option), T::Boolean)
    T.assert_type!(refute_none(option), T::Boolean)
    T.assert_type!(refute_some_payload(1, option), T::Boolean)
  end
end
