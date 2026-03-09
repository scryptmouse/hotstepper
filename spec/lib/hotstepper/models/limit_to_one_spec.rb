# frozen_string_literal: true

RSpec.describe Hotstepper::Models::LimitToOne do
  let!(:name) { "Unique Widget Name" }
  let!(:widget) { FactoryBot.create(:widget, name:) }
  let!(:whatsit) { FactoryBot.create(:whatsit, widget:) }

  describe ".only_one!" do
    it "returns the first record" do
      expect(Widget.where(name:).only_one!).to eq(widget)
    end

    context "when there is a duplicate" do
      let!(:duplicate) { FactoryBot.create(:widget, name:) }

      it "raises the expected error" do
        expect do
          Widget.where(name:).only_one!
        end.to raise_error(Hotstepper::Models::LimitToOne::TooManyMatches, "too many matches for scope")
      end
    end
  end

  describe ".only_one_or_initialize" do
    it "returns the first record if it exists" do
      expect(Widget.where(name:).only_one_or_initialize).to eq(widget)
    end

    it "initializes a new record if none exist" do
      expect(Widget.where(name: "Nonexistent Name").only_one_or_initialize).to be_a_new(Widget)
    end

    context "when there is a duplicate" do
      let!(:duplicate) { FactoryBot.create(:widget, name:) }

      it "raises the expected error" do
        expect do
          Widget.where(name:).only_one_or_initialize
        end.to raise_error(Hotstepper::Models::LimitToOne::TooManyMatches, "too many matches for scope")
      end
    end
  end
end
