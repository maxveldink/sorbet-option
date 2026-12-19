# typed: strict
# frozen_string_literal: true

require_relative "no_payload_on_none_error"

module Typed
  extend T::Sig

  # A monad representing an optional value: either Some payload or None.
  class Option
    extend T::Sig
    extend T::Helpers
    extend T::Generic

    abstract!
    sealed!

    Payload = type_member(:out)

    sig { abstract.returns(T::Boolean).checked(:tests) }
    def some?
    end

    sig { abstract.returns(T::Boolean).checked(:tests) }
    def none?
    end

    sig { abstract.returns(Payload).checked(:tests) }
    def payload
    end

    sig do
      abstract
        .type_parameters(:Fallback)
        .params(value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(value)
    end

    sig do
      abstract
        .type_parameters(:U)
        .params(_block: T.proc.params(arg0: Payload).returns(Option[T.type_parameter(:U)]))
        .returns(Option[T.type_parameter(:U)])
        .checked(:tests)
    end
    def and_then(&_block)
    end

    sig do
      abstract
        .type_parameters(:NewPayload)
        .params(_block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Option[T.type_parameter(:NewPayload)])
        .checked(:tests)
    end
    def map(&_block)
    end

    sig { abstract.params(block: T.proc.void).returns(T.self_type).checked(:tests) }
    def on_none(&block)
    end
  end

  class Some < Option
    extend T::Sig
    extend T::Generic

    Payload = type_member

    sig { override.returns(Payload).checked(:tests) }
    attr_reader :payload

    sig do
      type_parameters(:T)
        .params(payload: T.type_parameter(:T))
        .returns(Typed::Some[T.type_parameter(:T)])
        .checked(:tests)
    end
    def self.new(payload)
      super
    end

    sig { params(payload: Payload).void.checked(:tests) }
    def initialize(payload)
      @payload = payload
      super()
      freeze
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def some?
      true
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def none?
      false
    end

    sig do
      override
        .type_parameters(:Fallback)
        .params(_value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(_value)
      payload
    end

    sig do
      override
        .type_parameters(:U)
        .params(block: T.proc.params(arg0: Payload).returns(Option[T.type_parameter(:U)]))
        .returns(Option[T.type_parameter(:U)])
        .checked(:tests)
    end
    def and_then(&block)
      option = block.call(payload)
      return option if Option === T.unsafe(option)

      # Kernel#class: the block's value may be a BasicObject or override #class.
      option_class = Kernel.instance_method(:class).bind_call(option)
      raise TypeError, "Typed::Some#and_then expects its block to return a Typed::Option, " \
        "got #{option_class}. Use #map to wrap a plain value in a Typed::Some."
    end

    sig do
      override
        .type_parameters(:NewPayload)
        .params(block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Some[T.type_parameter(:NewPayload)])
        .checked(:tests)
    end
    def map(&block)
      Some.new(block.call(payload))
    end

    sig { override.params(_block: T.proc.void).returns(T.self_type).checked(:tests) }
    def on_none(&_block)
      self
    end

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when Some then other.payload == payload
      else false
      end
    end

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      case other
      when Some then other.payload.eql?(payload)
      else false
      end
    end

    sig { returns(Integer).checked(:tests) }
    def hash
      [Some, payload].hash
    end
  end

  class None < Option
    extend T::Sig
    extend T::Generic

    Payload = type_member { {fixed: T.noreturn} }

    sig { returns(Typed::None).checked(:tests) }
    def self.new
      super
    end

    sig { void.checked(:tests) }
    def initialize
      super
      freeze
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def some?
      false
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def none?
      true
    end

    sig { override.returns(T.noreturn).checked(:tests) }
    def payload
      raise NoPayloadOnNoneError
    end

    sig do
      override
        .type_parameters(:Fallback)
        .params(value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(value)
      value
    end

    sig do
      override
        .type_parameters(:U)
        .params(_block: T.proc.params(arg0: Payload).returns(Option[T.type_parameter(:U)]))
        .returns(None)
        .checked(:tests)
    end
    def and_then(&_block)
      self
    end

    sig do
      override
        .type_parameters(:NewPayload)
        .params(_block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(None)
        .checked(:tests)
    end
    def map(&_block)
      self
    end

    sig { override.params(block: T.proc.void).returns(T.self_type).checked(:tests) }
    def on_none(&block)
      block.call
      self
    end

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when None then true
      else false
      end
    end
    alias_method :eql?, :==

    sig { returns(Integer).checked(:tests) }
    def hash
      None.hash
    end
  end

  sig do
    type_parameters(:T)
      .params(payload: T.type_parameter(:T))
      .returns(Typed::Some[T.type_parameter(:T)])
      .checked(:tests)
  end
  def self.Some(payload)
    Some.new(payload)
  end

  sig { returns(Typed::None).checked(:tests) }
  def self.None
    None.new
  end
end
