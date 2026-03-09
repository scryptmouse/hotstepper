# frozen_string_literal: true

RSpec::Matchers.define :be_a_monadic_success do
  match do |actual|
    # Handle dry-validation, dry-types pseudo-monads.
    actual.then do |v|
      # :nocov:
      monadic_result = v.to_monad.try(:to_result)

      @actual = monadic_result if monadic_result.kind_of?(Dry::Monads::Result)
      # :nocov:
    end if actual.respond_to?(:to_monad)

    @actual ||= actual

    next false unless @actual.kind_of?(Dry::Monads::Result)

    if @actual.success? && instance_variable_defined?(:@expected_value)
      values_match? @expected_value, @actual.value!
    else
      @actual.success?
    end
  end

  chain :with do |value|
    @expected_value = value
  end

  description do
    "be a monadic success".then do |desc|
      if instance_variable_defined?(:@expected_value)
        "#{desc}, with a value matching #{@expected_value.inspect}"
      else
        desc
      end
    end
  end

  failure_message do |actual|
    if !actual.kind_of?(Dry::Monads::Result)
      "expected that #{actual.inspect} would be a monadic result"
    elsif actual.success? && instance_variable_defined?(:@expected_value)
      "expected that the successful result (#{actual.value!.inspect}) would match #{@expected_value.inspect}"
    else
      "expected that the result would be a success: #{actual.inspect}"
    end
  end
end

RSpec::Matchers.alias_matcher :succeed, :be_a_monadic_success

RSpec::Matchers.define :be_a_monadic_failure do
  match do |actual|
    # Handle dry-validation, dry-types pseudo-monads.
    actual.then do |v|
      # :nocov:
      monadic_result = v.to_monad.try(:to_result)

      @actual = monadic_result if monadic_result.kind_of?(Dry::Monads::Result)
      # :nocov:
    end if actual.respond_to?(:to_monad)

    @actual ||= actual

    next false unless @actual.kind_of?(Dry::Monads::Result)

    if @actual.failure?
      if instance_variable_defined?(:@key)
        @matched_actual = Array(@actual.failure).first

        values_match? @key, @matched_actual
      elsif instance_variable_defined?(:@value)
        @matched_actual = @actual.failure

        values_match? @value, @matched_actual
      else
        true
      end
    else
      false
    end
  end

  chain :with_key do |key|
    @key = key
  end

  chain :with do |value|
    @value = value
  end

  failure_message do |actual|
    if !actual.kind_of?(Dry::Monads::Result)
      "expected that #{actual.inspect} would be a monadic result"
    elsif actual.failure? && instance_variable_defined?(:@key)
      "expected that the failed result (#{@matched_actual.inspect}) would have a key matching #{@key.inspect}"
    elsif actual.failure? && instance_variable_defined?(:@value)
      "expected that the failed result (#{@matched_actual.inspect}) would match #{@value.inspect}"
    else
      "expected that the result would be a failure: #{actual.inspect}"
    end
  end

  diffable
end

RSpec::Matchers.alias_matcher :monad_fail, :be_a_monadic_failure
