# frozen_string_literal: true

module Hotstepper
  # Testing utilities for hotstepper.
  module Testing
  end
end

begin
  require "rspec/core"
  require "rspec/matchers"
rescue LoadError
  # :nocov:
  warn "RSpec is required for hotstepper testing utilities. Please add it to your Gemfile."

  return
  # :nocov:
else
  require_relative "../testing/matchers/00_disable_with"
  require_relative "../testing/matchers/dry_validation"
  require_relative "../testing/matchers/monadic"
  require_relative "../testing/matchers/negated"
  require_relative "../testing/contexts/operations"
end
