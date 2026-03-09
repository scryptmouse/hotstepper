# frozen_string_literal: true

RSpec.describe Hotstepper::ArelExt::PostgresHelpers do
  subject { Widget }

  describe ".arel_composite_attr" do
    it "produces an Arel::Nodes::SqlLiteral" do
      result = subject.arel_composite_attr(:content, "sub_field")

      expect(result).to be_a(Arel::Nodes::SqlLiteral)
    end

    it "includes the attribute name in the output" do
      result = subject.arel_composite_attr(:content, "sub_field")

      expect(result.to_s).to include("sub_field")
    end
  end

  describe ".arel_trigram_match" do
    it "produces a Grouping wrapping an Arel::Nodes::Or" do
      result = subject.arel_trigram_match(:content, "search term")

      expect(result).to be_a(Arel::Nodes::Grouping)
      expect(result.expr).to be_a(Arel::Nodes::Or)
    end

    it "contains trigram (%) and similarity (%>) infix operations" do
      result = subject.arel_trigram_match(:content, "search term")

      or_node = result.expr

      expect(or_node.left).to be_a(Arel::Nodes::InfixOperation)
      expect(or_node.left.operator).to eq("%")
      expect(or_node.right).to be_a(Arel::Nodes::InfixOperation)
      expect(or_node.right.operator).to eq("%>")
    end
  end
end
