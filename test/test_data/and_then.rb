# typed: true
# frozen_string_literal: true

class TestAndThen
  extend T::Sig

  sig { params(present: T::Boolean).returns(Typed::Option[Integer]) }
  def find_count(present)
    present ? Typed::Some.new(123) : Typed::None.new
  end

  sig { params(count: Integer).returns(Typed::Option[Float]) }
  def to_ratio(count)
    Typed::Some.new(count / 2.0)
  end

  sig { returns(Typed::Option[Float]) }
  def test_and_then
    find_count(true).and_then { |count| to_ratio(T.assert_type!(count, Integer)) }
  end

  sig { returns(Typed::Option[String]) }
  def test_map
    find_count(true).map { |count| T.assert_type!(count, Integer).to_s }
  end

  sig { returns(Typed::Option[Integer]) }
  def test_map_rejects_a_result_tied_to_the_input_type
    find_count(true).map { |count| count.to_s }
  end

  sig { returns(Typed::Option[Integer]) }
  def test_on_none_keeps_the_receiver_type
    find_count(true).on_none { puts "nothing found" }
  end

  sig { returns(Typed::Option[String]) }
  def test_and_then_rejects_a_plain_value
    find_count(true).and_then { |count| count.to_s }
  end

  sig { returns(Typed::Option[Integer]) }
  def test_shorthands
    T.assert_type!(Typed.Some(1), Typed::Some[Integer])
    T.assert_type!(Typed.None, Typed::None)
    Typed.Some(1)
  end
end
