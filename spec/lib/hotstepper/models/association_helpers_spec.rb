# frozen_string_literal: true

RSpec.describe Hotstepper::Models::AssociationHelpers do
  let!(:widget) { FactoryBot.create(:widget) }
  let!(:whatsits) { FactoryBot.create_list(:whatsit, 2, widget:) }

  describe ".associated_against?" do
    it "returns true if the association is defined" do
      expect(Widget.associated_against?(:whatsits, Whatsit)).to be true
    end

    it "returns false if the association is not defined" do
      expect(Widget.associated_against?(:nonexistent, Whatsit)).to be false
    end
  end

  describe "delegated scopes" do
    it "delegates scopes to the associated model" do
      expect(Whatsit.lookup_by_name(widget.name)).to include whatsits.first
    end

    it "delegates has_many scopes without duplicating records" do
      # sanity check
      expect(WidgetTag.by_tag_name("foo", "bar").where(widget:).count).to eq 2

      expect(Widget.by_tag_name("foo", "bar").where(id: widget.id).count).to eq 1
    end
  end

  describe "readonly association scopes" do
    it "defines associations as expected" do
      expect(widget.top_whatsit).to eq whatsits.first
      expect(widget.widget_tags.pluck(:tag_name)).to match_array %w[foo bar]
    end
  end

  describe ".has_association_for?" do
    it "returns true if the association is defined with no block condition" do
      expect(Widget.has_association_for?(:whatsits)).to be true
    end

    it "returns true if the association is defined and matches the block condition" do
      expect(Widget.has_association_for?(:whatsits) { _1.klass == Whatsit }).to be true
    end

    it "returns false if the association is defined but does not match the block condition" do
      expect(Widget.has_association_for?(:whatsits) { _1.klass == Widget }).to be false
    end

    it "returns false if the association is not defined with no block condition" do
      expect(Widget.has_association_for?(:nonexistent)).to be false
    end
  end
end
