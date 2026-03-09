# frozen_string_literal: true

# This is a dummy service used for testing the monadification of service results.
# It can be configured to return different types of monads based on the input parameters.
class Monadifier
  include Dry::Monads[:maybe, :result, :validated]

  def initialize(input, mode: :result, trustworthy: true)
    @input = input
    @mode = mode
    @trustworthy = trustworthy
  end

  def to_monad
    if @trustworthy
      case @mode
      in :maybe
        Some(@input)
      in :validated
        Invalid(@input)
      else
        Failure(@input)
      end
    else
      self
    end
  end

  def to_maybe
    if @trustworthy
      None()
    else
      Failure(@input)
    end
  end

  def to_result
    if @trustworthy
      Failure(@input)
    else
      Invalid(@input)
    end
  end

  def to_validated
    if @trustworthy
      Invalid(@input)
    else
      None()
    end
  end
end
