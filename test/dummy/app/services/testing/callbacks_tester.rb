# frozen_string_literal: true

module Testing
  # @see Testing::TestCallbacks
  class CallbacksTester < Hotstepper::Service
    include Dry::Initializer[undefined: false].define -> do
      param :callable, Hotstepper::Support::Types::Operation
    end

    # @return [Dry::Monads::Result]
    def call
      run_callbacks :execute do
        yield step1!
        yield step2!
        yield step3!
      end

      Success()
    end

    step! def step1
      Success()
    end

    around_step1 :call_around_step!

    step! :step2

    around_step2 :call_around_step!

    step! def step3
      Success()
    end

    around_step3 :call_around_step!

    private

    def call_around_step!(&)
      callable.(current_step, :started)

      yield

      callable.(current_step, :finished)
    end
  end
end
