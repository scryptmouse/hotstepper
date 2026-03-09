# frozen_string_literal: true

RSpec.describe "Monadic Matchers" do
  include Dry::Monads[:result]

  describe "a matcher for Success" do
    it "provides a matcher for success", :aggregate_failures do
      expect(Success(42)).to be_a_monadic_success
      expect(Success(42)).to succeed.with(42)
      expect(Success(42)).to succeed.with(a_value > 40)
      expect(Failure(42)).not_to succeed
    end

    it "has a description when it succeeds", :aggregate_failures do
      expect(succeed.with(42).description).to eq("succeed, with a value matching 42")
      expect(succeed.description).to eq("succeed")
    end

    it "catches invalid types" do
      expect do
        expect("not a monad").to be_a_monadic_success
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would be a monadic result/)
    end

    it "catches mismatches" do
      expect do
        expect(Success(42)).to succeed.with(43)
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would match 43/)
    end

    it "has the expected failure message when it fails" do
      expect do
        expect(Failure(42)).to succeed
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would be a success/)
    end

    it "has the expected failure message when negated" do
      expect do
        expect(Success(42)).not_to succeed
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /not to succeed/)
    end
  end

  describe "a matcher for Failure" do
    it "provides a matcher for failure", :aggregate_failures do
      expect(Failure(:error)).to be_a_monadic_failure
      expect(Failure(:error)).to monad_fail.with_key(:error)
      expect(Failure("Something went wrong")).to monad_fail.with(a_string_including("went wrong"))
      expect(Success(42)).not_to be_a_monadic_failure
    end

    it "catches non-results" do
      expect do
        expect("not a monad").to be_a_monadic_failure
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would be a monadic result/)
    end

    it "has the expected failure message when the key does not match" do
      expect do
        expect(Failure(:other_error)).to monad_fail.with_key(:error)
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would have a key matching :error/)
    end

    it "has the expected failure message when the value does not match" do
      expect do
        expect(Failure("Something went wrong")).to monad_fail.with("Nothing went wrong")
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would match "Nothing went wrong"/)
    end

    it "has the expected failure message when the result is a success" do
      expect do
        expect(Success(42)).to be_a_monadic_failure
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /would be a failure/)
    end

    it "has the expected failure message when negated" do
      expect do
        expect(Failure(:error)).not_to be_a_monadic_failure
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /not to be a monadic failure/)
    end
  end
end
