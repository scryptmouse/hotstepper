# frozen_string_literal: true

RSpec::Matchers.define :have_validation_error do
  match do |actual|
    next false unless actual.kind_of?(Dry::Validation::Result)

    @actual = @result = actual

    @errors = actual.errors.to_h

    failure? && error_on_path? && message_matches?
  end

  chain :on do |*path|
    case path
    in [String]
      @path = Dry::Schema::Path[path.first]
    else
      @path = Dry::Schema::Path[path]
    end
  end

  chain :with_message, :message

  chain :with_scope, :scope

  def failure? = @result.kind_of?(Dry::Validation::Result) && @result.failure?

  def error_on_path? = @path.blank? || @result.error?(@path)

  def message_matches?
    # :nocov:
    return true if @message.blank?
    # :nocov:

    @matcher = derive_message_matcher

    @messages = derive_messages

    @messages.any?(&@matcher)
  end

  def derive_messages
    if @path.blank?
      # :nocov:
      @result.errors.to_h.values.flatten
      # :nocov:
    else
      @result.errors.to_h.dig(*@path.to_a) || []
    end
  end

  def derive_message_matcher
    @scope ||= "dry_validation.errors"

    case @message
    when Symbol
      transliterated = I18n.t(@message, scope: @scope, raise: true)

      ->(msg) { msg == transliterated }
    when Regexp
      # :nocov:
      ->(msg) { msg.match?(@message) }
      # :nocov:
    else
      # :nocov:
      ->(msg) { msg == @message }
      # :nocov:
    end
  end

  failure_message do |actual|
    [].tap do |parts|
      case @result
      when Dry::Validation::Result
        parts << "expected the result to be a failure"

        if @result.failure?
          # :nocov:
          parts << " with an error at #{@path.keys.inspect}" if @path.present?

          parts << " with a message matching #{message.inspect}" if message.present?
          # :nocov:

          parts << ", errors were: #{@errors.inspect}"
        else
          parts << ", but it was a success."
        end
      else
        parts << "expected a Dry::Validation::Result, got #{@result.class}"
      end
    end.join
  end
end
