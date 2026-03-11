# frozen_string_literal: true

module Validation
  class TestModel < Dry::Validation::Contract
    params do
      required(:model).value(Hotstepper::Support::Types.ModelInstance("Widget")) { rails_present? & model? }
    end
  end
end
