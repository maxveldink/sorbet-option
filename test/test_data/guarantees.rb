# typed: strict
# frozen_string_literal: true

# SOO-8: inference and narrowing remain precise for known payloads.
class GuaranteeExamples
  extend T::Sig

  sig { params(option: Typed::Option[String]).void }
  def known(option)
    if option.is_a?(Typed::Some)
      T.assert_type!(option.payload, String)
    end

    case option
    when Typed::Some then T.assert_type!(option.payload, String)
    when Typed::None then nil
    else T.absurd(option)
    end
  end

  sig { params(value: Object).void }
  def unknown(value)
    if value.is_a?(Typed::Some)
      payload = value.payload
      T.assert_type!(payload, T.anything)
      puts payload.upcase if String === payload
    end
  end

  sig { void }
  def inference
    T.assert_type!(Typed::Some.new("hello"), Typed::Some[String])
    T.assert_type!(Typed.Some("hello"), Typed::Some[String])
    T.assert_type!(Typed.Some("hello").map { |s| s.length }, Typed::Some[Integer])
    T.assert_type!(Typed.Some("hello").and_then { |s| Typed.Some(s.length) }, Typed::Option[Integer])
    T.assert_type!(Typed.Some("hello").payload_or(1), T.any(String, Integer))
  end
end
