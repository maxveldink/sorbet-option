# typed: strict

require "minitest/assertions"
require "sorbet-option"

module Minitest
  # Assertions for checking Option variants and their payloads.
  #
  # Payload assertions are named assert_some_payload and refute_some_payload so
  # they can share this module with sorbet-result's assert_payload and refute_payload.
  module Assertions
    extend T::Sig

    # Asserts that the value is a Some, using the optional failure message.
    sig { params(option: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_some(option, msg = nil)
      assert_kind_of(Typed::Some, option, msg)
    end

    # Asserts that the value is a None, using the optional failure message.
    sig { params(option: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_none(option, msg = nil)
      assert_kind_of(Typed::None, option, msg)
    end

    # Refutes that the value is a Some, using the optional failure message.
    sig { params(option: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_some(option, msg = nil)
      refute_kind_of(Typed::Some, option, msg)
    end

    # Refutes that the value is a None, using the optional failure message.
    sig { params(option: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_none(option, msg = nil)
      refute_kind_of(Typed::None, option, msg)
    end

    # Asserts that a Some's payload equals exp, with an optional failure message.
    sig { params(exp: T.anything, option: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_some_payload(exp, option, msg = nil)
      assert_some(option, msg)
      # Minitest 6 rejects nil expectations in assert_equal.
      nil.equal?(T.unsafe(exp)) ? assert_nil(T.unsafe(option).payload, msg) : assert_equal(exp, T.unsafe(option).payload, msg)
    end

    # Refutes equality with a Some's payload, with an optional failure message.
    sig { params(exp: T.anything, option: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_some_payload(exp, option, msg = nil)
      assert_some(option, msg)
      refute_equal(exp, T.unsafe(option).payload, msg)
    end
  end
end
