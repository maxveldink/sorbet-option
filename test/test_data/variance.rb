# typed: strict
# frozen_string_literal: true

# SOO-8: safe widening, precise narrowing and unknown payloads.
class VarianceGuarantees
  extend T::Sig

  sig { params(value: Typed::Some[Integer]).returns(Typed::Some[Numeric]) }
  def widen(value)
    value
  end

  sig { returns(Typed::Option[String]) }
  def empty
    Typed.None
  end

  sig { params(value: Typed::Option[String]).void }
  def known(value)
    if value.is_a?(Typed::Some)
      T.assert_type!(value.payload, String)
    end
  end

  sig { params(value: Object).void }
  def unknown(value)
    if value.is_a?(Typed::Some)
      T.assert_type!(value.payload, T.anything)
      value.payload.upcase
    end
  end

  sig { params(value: Typed::Some[Numeric]).returns(Typed::Some[Integer]) }
  def narrow(value)
    value
  end

  sig { params(value: Typed::Option[String]).void }
  def incomplete(value)
    case value
    when Typed::Some then puts value.payload
    else T.absurd(value)
    end
  end
end
