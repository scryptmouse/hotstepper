# frozen_string_literal: true

RSpec.describe Hotstepper::Testing::Operations, type: :operation do
  let(:operation) { Hotstepper::Support::NullService.new }

  describe "expect_calling" do
    it "stores the last result and extracts success/failure values" do
      allow(operation).to receive(:call).and_return(Dry::Monads::Success(:success_value))

      expect do
        expect_calling.to be_a_monadic_success.with(:success_value)
      end.to change { last_result }.to(Dry::Monads::Success(:success_value))
        .and change { last_success }.to(:success_value)
        .and keep_the_same { last_failure }
    end

    it "stores the last result and extracts failure values" do
      allow(operation).to receive(:call).and_return(Dry::Monads::Failure(:failure_value))

      expect do
        expect_calling.to be_a_monadic_failure.with(:failure_value)
      end.to change { last_result }.to(Dry::Monads::Failure(:failure_value))
        .and keep_the_same { last_success }
        .and change { last_failure }.to(:failure_value)
    end

    it "handles non-monadic results" do
      allow(operation).to receive(:call).and_return("not a monad")

      expect do
        expect_calling.to eq("not a monad")
      end.to change { last_result }.to("not a monad")
        .and keep_the_same { last_success }
        .and keep_the_same { last_failure }
    end
  end

  describe "expect_calling_with" do
    it "passes arguments to the operation" do
      allow(operation).to receive(:call).with(1, 2, a: 3).and_return(Dry::Monads::Success(:result))

      expect do
        expect_calling_with(1, 2, a: 3).to be_a_monadic_success.with(:result)
      end.to change { last_result }.to(Dry::Monads::Success(:result))
        .and change { last_success }.to(:result)
    end
  end

  describe "be_the_result_with matcher" do
    it "matches the result of calling the operation with the given arguments" do
      allow(operation).to receive(:call).with(1, 2, a: 3).and_return(Dry::Monads::Success(:result))

      expect(:result).to be_the_result_with(1, 2, a: 3)
    end

    it "handles failures" do
      allow(operation).to receive(:call).with(1, 2).and_return(Dry::Monads::Failure(:error))

      expect(:error).not_to be_the_result_with(1, 2)
    end

    it "produces expected descriptions", :aggregate_failures do
      expect(be_the_result_with(Widget).description).to include("ModelClass(Widget)")
      expect(be_the_result_with(Widget.new).description).to include("Model(Widget")
      expect(be_the_result_with("foo").description).to include(%["foo"])
      expect(be_the_result_with([1, 2, 3]).description).to include("1, 2, 3")
      expect(be_the_result_with(a: 1, b: 2).description).to include("a: 1, b: 2")
    end
  end
end
