# frozen_string_literal: true

RSpec.describe Hotstepper::Models::LazyOrdering do
  subject { Whatsit }

  let!(:widget_1) { FactoryBot.create(:widget, content: "Alpha") }
  let!(:widget_2) { FactoryBot.create(:widget, content: "Bravo") }
  let!(:whastsit_1) { FactoryBot.create(:whatsit, widget: widget_1) }
  let!(:whastsit_2) { FactoryBot.create(:whatsit, widget: widget_2) }

  describe ".lazily_order" do
    it "returns an ActiveRecord::Relation ordered ascending by default" do
      result = subject.lazily_order(:label)

      expect(result).to be_a(ActiveRecord::Relation)
      expect(result.order_values).to be_present
    end

    it "accepts a descending direction" do
      result = subject.lazily_order(:label, :desc)

      expect(result).to be_a(ActiveRecord::Relation)
      expect(result.order_values).to be_present
    end

    it "falls back to ascending for invalid directions" do
      asc_result = subject.lazily_order(:label, :asc)
      invalid_result = subject.lazily_order(:label, :bogus)

      expect(invalid_result.order_values.map(&:to_sql)).to eq(asc_result.order_values.map(&:to_sql))
    end

    context "when a custom scope is defined" do
      it "uses the custom scopes correctly" do
        expect(subject.in_global_order.to_a).to eq [whastsit_1, whastsit_2]
      end
    end
  end
end
