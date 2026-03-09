# frozen_string_literal: true

module Hotstepper
  module Support
    class NamespaceWrapper
      include Dry::Core::Equalizer.new(:namespace)

      TAB = "  "

      # @return [String]
      attr_reader :namespace

      # @return [<String>]
      attr_reader :parts

      # @return [<String>]
      attr_reader :path

      # @return [Integer]
      attr_reader :size

      # @param [#to_s] input
      def initialize(input)
        # Ensure that our input is a properly camelized constant name.
        # It uses ActiveSupport's inflector at runtime, so it should
        # respect whatever custom inflections the user has defined.
        @namespace = input.to_s.camelize(:upper)

        @parts = namespace.split("::")

        @path = parts.map(&:underscore)

        @size = parts.size
      end

      def empty? = size.zero?

      # @param [#to_s] input
      # @return [Hotstepper::Support::FileWrapper]
      def file(input)
        Hotstepper::Support::FileWrapper.new(input, namespace: self)
      end

      # @param [String] content
      # @return [String]
      def wrap(content)
        # :nocov:
        return content if empty?
        # :nocov:

        sio = StringIO.new

        parts.each_with_index do |part, index|
          indentation = TAB * index

          sio.puts "#{indentation}module #{part}"
        end

        sio.puts content.strip.indent(size * 2)

        last_index = size - 1

        last_index.downto(0).each do |index|
          indentation = TAB * index

          sio.puts "#{indentation}end"
        end

        sio.string
      end
    end
  end
end
