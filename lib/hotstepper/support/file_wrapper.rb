# frozen_string_literal: true

module Hotstepper
  module Support
    # A wrapper around a file that we want to generate, which knows how to generate
    # its own path and name based on the namespace it's in.
    class FileWrapper
      include Dry::Core::Equalizer.new(:namespace, :name)

      # @return [String]
      TAB = "  "

      private_constant :TAB

      # @return [String]
      attr_reader :extension

      # @return [String]
      attr_reader :filename

      # The full constant name of the class or module, including its namespace.
      # @return [String]
      attr_reader :full_name

      # The proper base constant name of the class or module,
      # without its namespace.
      # @return [String]
      attr_reader :name

      # @return [Hotstepper::Support::NamespaceWrapper]
      attr_reader :namespace

      # The namespaced_file path to the object, suitable for use with `File.join`,
      # absent any of the Rails paths. For example, "Foo::Bar::Baz" would become `["foo", "bar", "baz.rb"]`.
      # @return [<String>]
      attr_reader :path

      # @param [#to_s] input
      # @param [Hotstepper::Support::NamespaceWrapper] namespace
      def initialize(input, namespace:, extension: "rb")
        @extension = extension

        @namespace = namespace

        # Ensure that our input is a properly camelized constant name.
        # It uses ActiveSupport's inflector at runtime, so it should
        # respect whatever custom inflections the user has defined.
        @name = input.to_s.camelize(:upper).demodulize

        @filename = [name.underscore, extension].compact_blank.join(?.).freeze

        @full_name = [*namespace.parts, name].join("::")

        @path = [*namespace.path, filename].freeze
      end

      # @return [Pathname]
      def to_operation_path = operations_root.join(*path)

      # @return [Pathname]
      def to_service_path = services_root.join(*path)

      private

      # @return [Pathname]
      def app_root = Pathname("app")

      # @return [Pathname]
      def operations_root = app_root.join("operations")

      # @return [Pathname]
      def services_root = app_root.join("services")
    end
  end
end
