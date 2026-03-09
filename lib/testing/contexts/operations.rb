# frozen_string_literal: true

require "hotstepper/testing/operations"

RSpec.shared_context "an operation" do
  subject(:operation) { described_class.new }
end

RSpec.configure do |config|
  config.include Hotstepper::Testing::Operations::ExampleHelpers, type: :operation

  config.include_context "an operation", type: :operation
end
