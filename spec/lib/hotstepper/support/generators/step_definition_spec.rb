# frozen_string_literal: true

RSpec.describe Hotstepper::Support::Generators::StepDefinition do
  describe ".parse" do
    it "handles parsing abstract steps", :aggregate_failures do
      expect(described_class.parse("foo?")).to be_abstract
      expect(described_class.parse("foo:abstract")).to be_abstract
      expect(described_class.parse("foo")).not_to be_abstract
    end

    it "raises an error with wacky input", :aggregate_failures do
      expect { described_class.parse("") }.to raise_error(ArgumentError)
    end
  end
end
