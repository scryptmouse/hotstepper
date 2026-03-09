# frozen_string_literal: true

module Hotstepper
  module ArelExt
    # Helpers for building Arel expressions.
    #
    # @note This should be `extend`ed on the model class as it is not a concern,
    #   it is sometimes used in instance methods on query building classes.
    module Helpers
      include Hotstepper::ArelExt::BaseHelpers
      include Hotstepper::ArelExt::ArrayEncoding
      include Hotstepper::ArelExt::JsonEncoding
      include Hotstepper::ArelExt::LtreeEncoding
      include Hotstepper::ArelExt::PostgresHelpers
    end
  end
end
