# frozen_string_literal: true

RSpec.describe "Testing dry-validation result matcher" do
  let(:contract) { Validation::TestModel.new }

  let!(:widget) { FactoryBot.create(:widget) }

  describe "have_validation_error" do
    it "fails correctly against a passing result", :aggregate_failures do
      result = contract.call(model: widget)

      expect(result).to succeed

      expect(result).not_to have_validation_error
    end

    it "works against a failing result" do
      result = contract.call(model: nil)

      expect(result).to monad_fail

      expect(result).to have_validation_error.on(:model).with_message(:model?)
    end

    it "generates the correct failure message against a success" do
      result = contract.call(model: widget)

      expect do
        expect(result).to have_validation_error
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /expected the result to be a failure, but it was a success/)
    end

    it "generates the correct failure message against a failure" do
      result = contract.call(model: nil)

      expect do
        expect(result).to have_validation_error.on("invalid_path")
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /expected the result to be a failure/)
    end

    it "handles an improper result" do
      expect do
        expect("not a result").to have_validation_error
      end.to raise_error(RSpec::Expectations::ExpectationNotMetError, /expected a Dry::Validation::Result/)
    end
  end
end
