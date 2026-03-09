# frozen_string_literal: true

RSpec.describe Hotstepper::ArelExt::LtreeEncoding do
  subject { Widget }

  describe ".arel_ltree" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_ltree("a.b.c")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end
  end

  describe ".arel_ltree_contains" do
    it "produces an Arel::Nodes::InfixOperation with @>" do
      result = subject.arel_ltree_contains(:content, "a.b")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("@>")
    end
  end

  describe ".arel_ltree_matches" do
    it "produces an Arel::Nodes::InfixOperation with ~" do
      result = subject.arel_ltree_matches(:content, "a.*")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("~")
    end
  end

  describe ".arel_ltree_matches_any_query" do
    it "produces an Arel::Nodes::InfixOperation with ?" do
      result = subject.arel_ltree_matches_any_query(:content, "a.b", "c.d")

      expect(result).to be_a(Arel::Nodes::InfixOperation)
      expect(result.operator).to eq("?")
    end
  end

  describe ".arel_ltree_matches_one_or_any" do
    context "with a single string" do
      it "delegates to arel_ltree_matches" do
        result = subject.arel_ltree_matches_one_or_any(:content, "a.b")

        expect(result).to be_a(Arel::Nodes::InfixOperation)
        expect(result.operator).to eq("~")
      end
    end

    context "with a single-element array" do
      it "delegates to arel_ltree_matches with the first element" do
        result = subject.arel_ltree_matches_one_or_any(:content, ["a.b"])

        expect(result).to be_a(Arel::Nodes::InfixOperation)
        expect(result.operator).to eq("~")
      end
    end

    context "with a ManyArray (2+ elements)" do
      it "delegates to arel_ltree_matches_any_query" do
        many = Hotstepper::ArelExt::Types::ManyArray[["a.b", "c.d"]]
        result = subject.arel_ltree_matches_one_or_any(:content, many)

        expect(result).to be_a(Arel::Nodes::InfixOperation)
        expect(result.operator).to eq("?")
      end
    end
  end
end
