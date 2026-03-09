# frozen_string_literal: true

RSpec.describe Hotstepper::Models::IdQuoting do
  let!(:widget) { FactoryBot.create(:widget) }

  describe "#quoted_id" do
    it "quotes the id" do
      expect(widget.quoted_id).to eq widget.id.to_s
    end

    it "returns nothing on new records" do
      expect(FactoryBot.build(:widget).quoted_id).to be_nil
    end
  end

  describe ".quoted_ids" do
    it "quotes the ids" do
      expect(Widget.quoted_ids).to include(widget.quoted_id)
    end
  end
end
