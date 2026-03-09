# frozen_string_literal: true

module Hotstepper
  module Support
    module Generators
      module Namespaced
        extend ActiveSupport::Concern

        include Common

        included do
          argument :namespace_name, type: :string, required: true,
            desc: "The namespace that the services and operations should live in"
        end

        # @return [void]
        def set_up_namespace!
          set_up_wrapped_namespace!(namespace_name)
        end
      end
    end
  end
end
