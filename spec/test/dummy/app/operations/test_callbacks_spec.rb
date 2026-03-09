# frozen_string_literal: true

RSpec.describe Testing::TestCallbacks, type: :operation do
  let(:callable) { instance_double(Hotstepper::Support::NullService) }

  before do
    allow(callable).to receive(:call).and_return(nil)
  end

  it "uses the around callbacks as expected" do
    expect_calling_with(callable).to succeed

    expect(callable).to have_received(:call).exactly(6).times
  end
end
