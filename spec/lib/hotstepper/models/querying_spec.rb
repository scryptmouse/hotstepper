# frozen_string_literal: true

RSpec.describe Hotstepper::Models::Querying do
  describe ".count_from_subquery" do
    it "returns the count of records in the subquery" do
      relation = Widget.where(content: "test")

      expect(Widget.count_from_subquery).to eq(Widget.count)
      expect(Widget.count_from_subquery(strip_order: true)).to eq(Widget.count)
      expect(Widget.count_from_subquery).to eq(relation.count_from_subquery)
    end
  end

  describe ".limited_to" do
    let!(:widget1) { FactoryBot.create(:widget, name: "Widget 1") }
    let!(:widget2) { FactoryBot.create(:widget, name: "Widget 2") }

    it "handles empty cases correctly", :aggregate_failures do
      expect(Widget.limited_to).to include(widget1).and(include(widget2))
      expect(Widget.limited_to(["something that would never match"])).to be_blank
    end

    it "returns a relation limited to the specified id or instance" do
      result = Widget.limited_to(widget1.id, nil, false, widget1)

      expect(result).to be_a(ActiveRecord::Relation).and(include(widget1)).and(exclude(widget2))
    end
  end

  describe ".sample" do
    let!(:widgets) { FactoryBot.create_list(:widget, 10) }

    it "returns a single random record when called without arguments" do
      result = Widget.sample

      expect(result).to be_a(Widget)
    end

    it "returns the specified number of random records when called with an integer argument" do
      result = Widget.sample(3)

      expect(result).to be_a(ActiveRecord::Relation)
      expect(result.size).to eq(3)
    end

    it "returns a single random record when called with nil" do
      result = Widget.sample(nil)

      expect(result).to be_a(Widget)
    end
  end
end
