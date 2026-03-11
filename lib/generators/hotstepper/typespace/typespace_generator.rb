# frozen_string_literal: true

module Hotstepper
  class TypespaceGenerator < Rails::Generators::Base
    include Hotstepper::Support::Generators::Common
    include Hotstepper::Support::Generators::Namespaced

    source_root File.expand_path("templates", __dir__)

    def prepare!
      set_up_namespace!

      @types = namespaced_file("Types")
    end

    def generate_type!
      template "types.rb", types.to_service_path
    end

    private

    # @return [Hotstepper::Support::Generators::FileWrapper]
    attr_reader :types
  end
end
