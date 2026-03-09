# frozen_string_literal: true

module Hotstepper
  module Support
    module Generators
      module ServiceOperations
        extend ActiveSupport::Concern

        include Common
        include Namespaced
      end
    end
  end
end
