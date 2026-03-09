# frozen_string_literal: true

module Hotstepper
  # Generate a service and operation pair using Hotstepper conventions.
  class ServiceGenerator < Rails::Generators::Base
    include Hotstepper::Support::Generators::Common
    include Hotstepper::Support::Generators::Namespaced

    source_root File.expand_path("templates", __dir__)

    DEFAULT_PARENT = "Hotstepper::Service"

    DEFAULT_STEPS = ["prepare"].freeze

    argument :operation_name, type: :string, required: true,
      desc: "a verb, e.g. Create"

    argument :service_name, type: :string, required: true,
      desc: "a noun, e.g. Creator"

    class_option :abstract, type: :boolean, default: false,
      desc: <<~TEXT.strip.squish
      Whether to generate an abstract service and skip generating the operation. Implies --skip-operation and --skip-service-implementation.
      TEXT

    class_option :parent, type: :string, required: true,
      default: DEFAULT_PARENT,
      desc: "The abstract class to inherit from."

    class_option :operation, type: :boolean,
      desc: "Whether to generate the operation."

    class_option :service_implementation, type: :boolean,
      desc: "Whether to generate the service implementation. Defaults to false if --abstract or if --parent is not the default."

    class_option :steps, type: :array,
      desc: %{The steps to define on the service. Defaults to `["prepare"]` unless --abstract.}

    class_option :matcher, type: :boolean, default: false,
      desc: "Whether to activate dry-matcher on the operation."

    def prepare!
      set_up_namespace!

      @parent_service_class = options[:parent].presence || DEFAULT_PARENT

      @skip_operation = determine_whether_to_skip_operation

      @skip_service_implementation = determine_whether_to_skip_service_implementation

      @steps = parse_steps(options[:steps].presence || default_steps)

      @operation = namespaced_file(operation_name)

      @service = namespaced_file(service_name)
    end

    def generate_files!
      validate_steps!
    rescue StepsInvalid => e
      say_status :error, e.message
    else
      unless skip_operation?
        template "operation.rb", operation.to_operation_path
      end

      template "service.rb", service.to_service_path
    end

    private

    def abstract? = options[:abstract]

    def default_steps = inheriting_from_other_parent? ? [] : DEFAULT_STEPS

    # @param [<String>] raw_steps
    # @return [<Hotstepper::Support::Generators::StepDefinition>]
    def parse_steps(raw_steps) = Hotstepper::Support::Generators::StepDefinition.parse_many(raw_steps)

    # @return [Boolean]
    def determine_whether_to_skip_operation
      return options[:operation].blank? if options.key?(:operation)

      abstract?
    end

    # @return [Boolean]
    def determine_whether_to_skip_service_implementation
      return options[:service_implementation].blank? if options.key?(:service_implementation)

      inheriting_from_other_parent?
    end

    def inheriting_from_other_parent? = parent_service_class != DEFAULT_PARENT

    # @return [String]
    attr_reader :parent_service_class

    # @return [Hotstepper::Support::FileWrapper]
    attr_reader :operation

    # @return [Hotstepper::Support::FileWrapper]
    attr_reader :service

    # @return [Boolean]
    attr_reader :skip_operation

    alias skip_operation? skip_operation

    # @return [Boolean]
    attr_reader :skip_service_implementation

    alias skip_service_implementation? skip_service_implementation

    # @return [<Hotstepper::Support::Generators::StepDefinition>]
    attr_reader :steps

    def use_dry_matcher? = options[:matcher]

    def validate_steps!
      _, invalid = steps.partition(&:valid?)

      return if invalid.empty?

      invalid.each do |step|
        say_status :error, "Invalid step: #{step.name.inspect}"
        step.errors.full_messages.each do |message|
          say_status :error, "  #{message}"
        end
      end

      raise StepsInvalid, "One or more step definitions were invalid. See above for details."
    end

    class StepsInvalid < StandardError; end
  end
end
