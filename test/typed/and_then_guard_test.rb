# typed: true
# frozen_string_literal: true

require "test_helper"
require "open3"
require "rbconfig"

class AndThenGuardTest < Minitest::Test
  # The production Option guarantee must not depend on signature checks.
  def test_guard_in_both_runtime_check_modes
    ["enabled", "disabled"].each do |mode|
      script = <<~RUBY
        require "sorbet-option"
        T::Configuration.enable_checking_for_sigs_marked_checked_tests if ARGV.fetch(0) == "enabled"
        class PretendOption
          def is_a?(_type) = true
          def class = String
        end
        some = Typed::Some.new(1)
        [Typed::Some.new(2), Typed::None.new].each do |expected|
          abort "valid option changed" unless some.and_then { expected }.equal?(expected)
        end
        [[5, "Integer"], [PretendOption.new, "PretendOption"], [BasicObject.new, "BasicObject"]].each do |value, class_name|
          begin
            some.and_then { value }
            abort "non-Option escaped"
          rescue TypeError => error
            abort error.message unless error.message.include?(class_name) && error.message.include?("#map")
          end
        end
        puts "guard works"
      RUBY
      stdout, stderr, status = Open3.capture3(RbConfig.ruby, "-Ilib", "-e", script, mode)

      assert(status.success?, "#{mode}: #{stderr}")
      assert_equal("guard works\n", stdout)
    end
  end

  # Signature checking is opt-in: on_none without a block works by default and breaks a checked signature.
  def test_signatures_are_checked_only_after_opting_in
    ["disabled", "enabled"].each do |mode|
      script = <<~RUBY
        require "sorbet-option"
        T::Configuration.enable_checking_for_sigs_marked_checked_tests if ARGV.fetch(0) == "enabled"
        some = Typed::Some.new(1)
        begin
          result = T.unsafe(some).on_none
          puts(result.equal?(some) ? "returned receiver" : "wrong value")
        rescue TypeError
          puts "TypeError"
        end
      RUBY
      stdout, stderr, status = Open3.capture3(RbConfig.ruby, "-Ilib", "-e", script, mode)

      assert(status.success?, "#{mode}: #{stderr}")
      assert_equal((mode == "enabled") ? "TypeError\n" : "returned receiver\n", stdout)
    end
  end
end
