# frozen_string_literal: true

RSpec.describe Hotstepper::Models::View do
  let!(:widget) { FactoryBot.create(:widget) }
  let!(:whatsit) { FactoryBot.create(:whatsit, widget:) }

  subject { widget.widget_top_whatsit }

  it { is_expected.to be_readonly }
end
