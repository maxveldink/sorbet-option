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

    # Reports whether this option is a Some.
    sig { abstract.returns(T::Boolean).checked(:tests) }
    def some?
    end

    # Reports whether this option is a None.
    sig { abstract.returns(T::Boolean).checked(:tests) }
    def none?
    end

    # Returns the payload, or raises for None.
    sig { abstract.returns(Payload).checked(:tests) }
    def payload
    end

    # Returns the payload or the supplied fallback.
    sig do
      abstract
        .type_parameters(:Fallback)
        .params(value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(value)
    end

    # Chains an Option-returning block on a present payload.
    sig do
      abstract
        .type_parameters(:U)
        .params(_block: T.proc.params(arg0: Payload).returns(Option[T.type_parameter(:U)]))
        .returns(Option[T.type_parameter(:U)])
        .checked(:tests)
    end
    def and_then(&_block)
    end

    # Transforms a present payload into a new Some.
    sig do
      abstract
        .type_parameters(:NewPayload)
        .params(_block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Option[T.type_parameter(:NewPayload)])
        .checked(:tests)
    end
    def map(&_block)
    end

    # Runs a block for None and returns this option.
    sig { abstract.params(block: T.proc.void).returns(T.self_type).checked(:tests) }
    def on_none(&block)
    end
  end

  # A present value, frozen after construction.
  class Some < Option
    extend T::Sig
    extend T::Generic

    Payload = type_member(:out)

    # Returns the present payload.
    sig { override.returns(Payload).checked(:tests) }
    attr_reader :payload

    # Creates a frozen Some containing the given payload.
    sig do
      type_parameters(:T)
        .params(payload: T.type_parameter(:T))
        .returns(Typed::Some[T.type_parameter(:T)])
        .checked(:tests)
    end
    def self.new(payload)
      # Sorbet cannot relate Class#new's attached class to this method's type parameter.
      T.unsafe(super)
    end

    # Initializes and freezes a Some containing the payload.
    sig { params(payload: Payload).void.checked(:tests) }
    def initialize(payload)
      @payload = payload
      super()
      freeze
    end

    # Returns true.
    sig { override.returns(T::Boolean).checked(:tests) }
    def some?
      true
    end

    # Returns false.
    sig { override.returns(T::Boolean).checked(:tests) }
    def none?
      false
    end

    # Returns the present payload without using the fallback.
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

    # Returns the block’s Option result, rejecting other values.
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

    # Returns a Some containing the transformed payload.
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

    # Returns this Some without running the block.
    sig { override.params(_block: T.proc.void).returns(T.self_type).checked(:tests) }
    def on_none(&_block)
      self
    end

    # Compares Some payloads using Ruby equality.
    # T.anything includes BasicObject; preserve the payload's own equality dispatch.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when Some then T.unsafe(other.payload) == payload
      else false
      end
    end

    # Compares Some payloads using Ruby key equality.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      case other
      when Some then T.unsafe(other.payload).eql?(payload)
      else false
      end
    end

    # Returns a hash based on the variant and payload.
    sig { returns(Integer).checked(:tests) }
    def hash
      [Some, payload].hash
    end
  end

  # An absent value with no payload.
  class None < Option
    extend T::Sig
    extend T::Generic

    Payload = type_member(:out) { {fixed: T.noreturn} }

    # Creates a frozen None.
    sig { returns(Typed::None).checked(:tests) }
    def self.new
      super
    end

    # Initializes and freezes a None.
    sig { void.checked(:tests) }
    def initialize
      super
      freeze
    end

    # Returns false.
    sig { override.returns(T::Boolean).checked(:tests) }
    def some?
      false
    end

    # Returns true.
    sig { override.returns(T::Boolean).checked(:tests) }
    def none?
      true
    end

    # Raises NoPayloadOnNoneError because None has no payload.
    sig { override.returns(T.noreturn).checked(:tests) }
    def payload
      raise NoPayloadOnNoneError
    end

    # Returns the supplied fallback.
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

    # Returns this None without running the block.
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

    # Returns this None without running the block.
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

    # Runs the block and returns this None.
    sig { override.params(block: T.proc.void).returns(T.self_type).checked(:tests) }
    def on_none(&block)
      block.call
      self
    end

    # Returns whether the other value is None.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when None then true
      else false
      end
    end

    # Compares None values using Ruby key equality.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      None === other
    end

    # Returns the hash shared by None values.
    sig { returns(Integer).checked(:tests) }
    def hash
      None.hash
    end
  end

  # Creates a frozen Some containing the given payload.
  sig do
    type_parameters(:T)
      .params(payload: T.type_parameter(:T))
      .returns(Typed::Some[T.type_parameter(:T)])
      .checked(:tests)
  end
  def self.Some(payload)
    Some.new(payload)
  end

  # Creates a frozen None.
  sig { returns(Typed::None).checked(:tests) }
  def self.None
    None.new
  end
end
