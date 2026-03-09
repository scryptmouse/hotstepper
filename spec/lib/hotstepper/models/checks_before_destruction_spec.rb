# frozen_string_literal: true

RSpec.describe Hotstepper::Models::ChecksBeforeDestruction do
  let!(:widget) { FactoryBot.create(:widget) }
  let!(:whatsit) { FactoryBot.create(:whatsit, widget:) }

  describe "#has_existing_association?" do
    it "finds associated records" do
      expect(widget).to have_existing_association(:whatsits)
    end
  end

  describe "#has_protected_dependents?" do
    it "tracks the actual existence of protected dependents" do
      expect do
        whatsit.destroy!
      end.to change { widget.reload.has_protected_dependents? }.from(true).to(false)
        .and change { widget.reload.protected_dependents.count }.from(1).to(0)
    end

    it "does nothing when there are no protected dependents" do
      expect(whatsit).not_to have_protected_dependents
    end
  end
end
