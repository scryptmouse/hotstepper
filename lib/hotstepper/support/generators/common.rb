# frozen_string_literal: true

module Hotstepper
  module Support
    module Generators
      module Common
        extend ActiveSupport::Concern

        private

        # @return [Hotstepper::Support::NamespaceWrapper]
        attr_reader :namespace

        # @return [Pathname]
        def operations_root = Rails.root.join("app", "operations")

        # @return [Pathname]
        def services_root = Rails.root.join("app", "services")

        # @param [#to_s] input
        # @return [void]
        def set_up_wrapped_namespace!(input)
          @namespace = Hotstepper::Support::NamespaceWrapper.new(input)
        end

        # @param [#to_s] input
        # @return [Hotstepper::Support::FileWrapper]
        def namespaced_file(input) = namespace.file(input)

        # @return [void]
        def nest_under_namespace(&)
          content = capture(&)

          concat(namespace.wrap(content))
        end
      end
    end
  end
end
