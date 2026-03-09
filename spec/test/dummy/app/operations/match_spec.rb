# frozen_string_literal: true

RSpec.describe Testing::Match, type: :operation do
  describe "when matching" do
    it "works as expected", :aggregate_failures do
      expect do |b|
        operation.call(true) do |m|
          m.success(&b)

          m.failure {}
        end
      end.to yield_with_args(true)

      expect do |b|
        operation.call(false) do |m|
          m.success {}

          m.failure(&b)
        end
      end.to yield_with_args(:failure)
    end
  end
end
