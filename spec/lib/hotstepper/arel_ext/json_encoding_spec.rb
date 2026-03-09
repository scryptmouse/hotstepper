# frozen_string_literal: true

RSpec.describe Hotstepper::ArelExt::JsonEncoding do
  subject { Widget }

  describe ".arel_json_contains" do
    it "produces an Arel::Nodes::InfixOperation with @>" do
      result = subject.arel_json_contains(:content, foo: "bar")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("@>")
    end
  end

  describe ".arel_json_has_key" do
    it "produces an Arel::Nodes::InfixOperation with ?" do
      result = subject.arel_json_has_key(:content, "my_key")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("?")
    end
  end

  describe ".arel_json_get_path" do
    it "produces an Arel::Nodes::InfixOperation with #>" do
      result = subject.arel_json_get_path(:content, "level1", "level2")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("#>")
    end

    it "raises when no path parts are given" do
      expect { subject.arel_json_get_path(:content) }.to raise_error("Must have at least one part")
    end
  end

  describe ".arel_json_get_path_as_text" do
    it "produces an Arel::Nodes::InfixOperation with #>>" do
      result = subject.arel_json_get_path_as_text(:content, "level1", "level2")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("#>>")
    end

    it "raises when no path parts are given" do
      expect { subject.arel_json_get_path_as_text(:content) }.to raise_error("Must have at least one part")
    end
  end

  describe ".arel_json_get" do
    it "produces an Arel::Nodes::InfixOperation with ->" do
      result = subject.arel_json_get(:content, "key")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("->")
    end
  end

  describe ".arel_json_get_as_text" do
    it "produces an Arel::Nodes::InfixOperation with ->>" do
      result = subject.arel_json_get_as_text(:content, "key")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("->>")
    end
  end

  describe ".arel_json_cast_property" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_json_cast_property(:content, "key", "int")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end
  end

  describe ".arel_json_partial_update" do
    it "produces an Arel::Nodes::InfixOperation with ||" do
      result = subject.arel_json_partial_update(:content, foo: "bar")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("||")
    end
  end
end
