# typed: strict
# frozen_string_literal: true

require "minitest/autorun"
require "minitest/option_assertions"

require "debug"

require "sorbet-option"

T::Configuration.enable_checking_for_sigs_marked_checked_tests
