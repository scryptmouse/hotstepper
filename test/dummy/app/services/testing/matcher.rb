# frozen_string_literal: true

module Testing
  # @see Testing::Match
  class Matcher < Hotstepper::Service
    include Dry::Initializer[undefined: false].define -> do
      param :whether_to_succeed, Hotstepper::Support::Types::Bool
    end

    # @return [Dry::Monads::Result]
    def call
      run_callbacks :execute do
        yield perform!
      end

      Success true
    end

    step! def perform
      return Failure(:failure) unless whether_to_succeed

      Success()
    end
  end
end
