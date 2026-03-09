# frozen_string_literal: true

RSpec.describe UniqueItemsValidator do
  let(:items) { [] }
  let(:model) { described_class::TestModel.new(items:) }

  subject { model }

  context "when the items are blank" do
    it { is_expected.to be_valid }
  end

  context "when the items are unique" do
    let(:items) { %w[a b c] }

    it { is_expected.to be_valid }
  end

  context "when the items are not unique" do
    let(:items) { %w[a a a] }

    it { is_expected.not_to be_valid }

    it "has the expected error message" do
      model.invalid?

      expect(model.errors[:items]).to include("has 2 duplicate items")
    end
  end
end
