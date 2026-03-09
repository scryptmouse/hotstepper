# frozen_string_literal: true

RSpec.describe Hotstepper::Common do
  describe Hotstepper::Common::Container do
    it "resolves registered operations" do
      expect do
        expect(described_class["validation.test_model"]).to respond_to :call
      end.to execute_safely
    end

    context "when the common container is missing or otherwise not configured" do
      around do |example|
        original_container = Hotstepper.config.common.container

        Hotstepper.config.common.container = nil

        example.run
      ensure
        Hotstepper.config.common.container = original_container
      end

      it "raises a MissingCommonContainerError" do
        expect do
          described_class["validation.test_model"]
        end.to raise_error(Hotstepper::MissingCommonContainerError)
      end
    end
  end

  describe Hotstepper::Common::CallsOperation do
    let!(:widget) { FactoryBot.create(:widget) }

    it "can call out to a common operation" do
      expect(widget.call_operation("validation.test_model", model: widget)).to succeed
    end
  end
end
