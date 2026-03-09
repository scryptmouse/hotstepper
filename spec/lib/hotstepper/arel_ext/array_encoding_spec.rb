# frozen_string_literal: true

RSpec.describe Hotstepper::ArelExt::ArrayEncoding do
  subject { Widget }

  describe ".arel_encode_enum_array" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_encode_enum_array("value_a", "value_b", enum_type: "my_enum")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end
  end

  describe ".arel_encode_int_array" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_encode_int_array(1, 2, 3)

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end

    it "accepts a flat array" do
      result = subject.arel_encode_int_array([10, 20])

      expect(result).to be_a(Arel::Nodes::NamedFunction)
    end
  end

  describe ".arel_encode_lquery_array" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_encode_lquery_array("a.b", "c.d")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end
  end

  describe ".arel_encode_ltree_array" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_encode_ltree_array("a.b.c", "d.e.f")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end
  end

  describe ".arel_encode_text_array" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_encode_text_array("hello", "world")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end

    it "accepts a flat array" do
      result = subject.arel_encode_text_array(["foo", "bar"])

      expect(result).to be_a(Arel::Nodes::NamedFunction)
    end
  end

  describe ".arel_value_in_array" do
    it "produces an Arel::Nodes::Equality" do
      array_col = subject.arel_table[:content]
      result = subject.arel_value_in_array("needle", array_col)

      expect(result).to be_a(Arel::Nodes::Equality)
    end
  end
end
