# frozen_string_literal: true

RSpec.describe Hotstepper::ArelExt::BaseHelpers do
  subject { Widget }

  describe ".arel_text_contains" do
    it "produces an Arel::Nodes::Matches" do
      result = subject.arel_text_contains(:content, "hello")

      expect(result).to be_a(Arel::Nodes::Matches)
    end
  end

  describe ".escape_ilike_needle" do
    it "escapes % characters" do
      expect(subject.escape_ilike_needle("100%")).to eq('100\%')
    end

    it "escapes _ characters" do
      expect(subject.escape_ilike_needle("some_thing")).to eq('some\_thing')
    end

    it "escapes both % and _ characters" do
      expect(subject.escape_ilike_needle("100%_done")).to eq('100\%\_done')
    end

    it "returns unchanged string when no special characters" do
      expect(subject.escape_ilike_needle("hello")).to eq("hello")
    end
  end

  describe ".arel_as" do
    it "produces an Arel::Nodes::As" do
      left = subject.arel_table[:content]
      right = Arel.sql("alias_name")

      result = subject.arel_as(left, right)

      expect(result).to be_a(Arel::Nodes::As)
    end
  end

  describe ".arel_case" do
    it "produces an Arel::Nodes::Case" do
      result = subject.arel_case do |stmt|
        stmt.when(Arel::Nodes.build_quoted(true)).then(Arel::Nodes.build_quoted(1))
        stmt.else(Arel::Nodes.build_quoted(0))
      end

      expect(result).to be_a(Arel::Nodes::Case)
    end

    it "produces an Arel::Nodes::NamedFunction when cast_to is provided" do
      result = subject.arel_case(cast_to: "int") do |stmt|
        stmt.when(Arel::Nodes.build_quoted(true)).then(Arel::Nodes.build_quoted(1))
        stmt.else(Arel::Nodes.build_quoted(0))
      end

      expect(result).to be_a(Arel::Nodes::NamedFunction)
    end

    it "accepts an expression argument" do
      result = subject.arel_case(subject.arel_table[:content]) do |stmt|
        stmt.when(Arel::Nodes.build_quoted("a")).then(Arel::Nodes.build_quoted(1))
      end

      expect(result).to be_a(Arel::Nodes::Case)
    end
  end

  describe ".arel_cast" do
    it "produces an Arel::Nodes::NamedFunction for CAST" do
      result = subject.arel_cast("hello", "text")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("CAST")
    end
  end

  describe ".arel_coalesce" do
    it "produces an Arel::Nodes::NamedFunction for COALESCE" do
      result = subject.arel_coalesce(subject.arel_table[:content], "default")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("COALESCE")
    end
  end

  describe ".arel_if_else" do
    it "produces an Arel::Nodes::Case" do
      result = subject.arel_if_else(
        subject.arel_table[:content].eq("test"),
        "yes",
        "no"
      )

      expect(result).to be_a(Arel::Nodes::Case)
    end
  end

  describe ".arel_infix" do
    it "produces an Arel::Nodes::InfixOperation" do
      result = subject.arel_infix("||", subject.arel_table[:content], Arel::Nodes.build_quoted("suffix"))

      expect(result).to be_a(Arel::Nodes::InfixOperation)
    end
  end

  describe ".arel_literal" do
    it "produces an Arel::Nodes::SqlLiteral" do
      result = subject.arel_literal("raw_sql")

      expect(result).to be_a(Arel::Nodes::SqlLiteral)
      expect(result).to eq("raw_sql")
    end
  end

  describe ".arel_named_fn" do
    it "produces an Arel::Nodes::NamedFunction" do
      result = subject.arel_named_fn("hello", "friend")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.name).to eq("hello")
    end

    it "auto-quotes non-Arel arguments" do
      result = subject.arel_named_fn("LOWER", "TEXT")

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.expressions.first).to be_a(Arel::Nodes::Quoted)
    end

    it "preserves Arel node arguments without re-quoting" do
      node = subject.arel_table[:content]
      result = subject.arel_named_fn("LOWER", node)

      expect(result).to be_a(Arel::Nodes::NamedFunction)
      expect(result.expressions.first).to be_a(Arel::Attributes::Attribute)
    end
  end

  describe ".arel_not" do
    it "produces an Arel::Nodes::Not" do
      expr = subject.arel_table[:content].eq("test")
      result = subject.arel_not(expr)

      expect(result).to be_a(Arel::Nodes::Not)
    end
  end

  describe ".arel_quote" do
    it "produces an Arel::Nodes::Quoted for plain values" do
      result = subject.arel_quote("hello")

      expect(result).to be_a(Arel::Nodes::Quoted)
    end

    it "returns Arel nodes unchanged" do
      node = subject.arel_table[:content].eq("test")
      result = subject.arel_quote(node)

      expect(result).to equal(node)
    end
  end

  describe ".arel_attr_in_query" do
    it "produces an Arel::Nodes::In" do
      subquery = Widget.where(content: "test")
      result = subject.arel_attr_in_query(:content, subquery)

      expect(result).to be_a(Arel::Nodes::In)
    end
  end

  describe ".arel_expr_in_query" do
    it "produces an Arel::Nodes::In" do
      subquery = Widget.where(content: "test")
      result = subject.arel_expr_in_query(subject.arel_table[:content], subquery)

      expect(result).to be_a(Arel::Nodes::In)
    end
  end

  describe ".arel_quote_query" do
    it "produces an Arel::Nodes::SqlLiteral from an object responding to #to_sql" do
      query = Widget.where(content: "test")
      result = subject.arel_quote_query(query)

      expect(result).to be_a(Arel::Nodes::SqlLiteral)
    end

    it "produces an Arel::Nodes::SqlLiteral from a string" do
      result = subject.arel_quote_query("SELECT 1")

      expect(result).to be_a(Arel::Nodes::SqlLiteral)
    end

    it "raises TypeError for unquotable objects" do
      expect { subject.arel_quote_query(123) }.to raise_error(TypeError, /cannot quote query/)
    end
  end

  describe ".arel_grouped" do
    it "produces an Arel::Nodes::Grouping" do
      expr = subject.arel_table[:content].eq("test")
      result = subject.arel_grouped(expr)

      expect(result).to be_a(Arel::Nodes::Grouping)
    end
  end

  describe ".arel_grouping" do
    it "is an alias for arel_grouped" do
      expect(subject.method(:arel_grouping)).to eq(subject.method(:arel_grouped))
    end
  end

  describe ".arel_apply_order_to" do
    let(:expression) { subject.arel_table[:content] }

    it "produces ascending nulls last ordering by default" do
      result = subject.arel_apply_order_to(expression, "asc")

      expect(result).to be_a(Arel::Nodes::NullsLast)
    end

    it "produces descending nulls first ordering" do
      result = subject.arel_apply_order_to(expression, "desc")

      expect(result).to be_a(Arel::Nodes::NullsFirst)
    end

    it "respects explicit nulls: 'first'" do
      result = subject.arel_apply_order_to(expression, "asc", nulls: "first")

      expect(result).to be_a(Arel::Nodes::NullsFirst)
    end

    it "respects explicit nulls: 'last'" do
      result = subject.arel_apply_order_to(expression, "desc", nulls: "last")

      expect(result).to be_a(Arel::Nodes::NullsLast)
    end
  end

  describe ".arel_and_expressions" do
    let(:expr_a) { subject.arel_table[:content].eq("a") }
    let(:expr_b) { subject.arel_table[:content].eq("b") }
    let(:expr_c) { subject.arel_table[:content].eq("c") }

    it "returns the single expression when only one is given" do
      result = subject.arel_and_expressions(expr_a)

      expect(result).to equal(expr_a)
    end

    it "yields and returns the single expression when a block is given" do
      result = subject.arel_and_expressions(:content) do |attr|
        subject.arel_table[attr].not_eq(nil)
      end

      expect(result).to be_a(Arel::Nodes::NotEqual)
    end

    it "skips blank expressions" do
      result = subject.arel_and_expressions(expr_a, nil, expr_b)

      expect(result).to be_a(Arel::Nodes::And)
    end

    it "skips blank yielded expressions" do
      values = ["a", nil, "b"]
      result = subject.arel_and_expressions(*values) do |val|
        subject.arel_table[:content].eq(val) if val.present?
      end

      expect(result).to be_a(Arel::Nodes::And)
    end

    it "unwraps Grouping accumulators via .expr.and" do
      grouped = Arel::Nodes::Grouping.new(expr_a)
      result = subject.arel_and_expressions(grouped, expr_b)

      expect(result).to be_a(Arel::Nodes::And)
    end

    it "produces an And node for multiple expressions" do
      result = subject.arel_and_expressions(expr_a, expr_b)

      expect(result).to be_a(Arel::Nodes::And)
    end

    it "chains multiple expressions together" do
      result = subject.arel_and_expressions(expr_a, expr_b, expr_c)

      expect(result).to be_a(Arel::Nodes::And)
    end

    it "supports a block for transforming expressions" do
      result = subject.arel_and_expressions(:content, :created_at) do |attr|
        subject.arel_table[attr].not_eq(nil)
      end

      expect(result).to be_a(Arel::Nodes::And)
    end
  end

  describe ".arel_or_expressions" do
    let(:expr_a) { subject.arel_table[:content].eq("a") }
    let(:expr_b) { subject.arel_table[:content].eq("b") }
    let(:expr_c) { subject.arel_table[:content].eq("c") }

    it "returns the single expression when only one is given" do
      result = subject.arel_or_expressions(expr_a)

      expect(result).to equal(expr_a)
    end

    it "yields and returns the single expression when a block is given" do
      result = subject.arel_or_expressions(:content) do |attr|
        subject.arel_table[attr].not_eq(nil)
      end

      expect(result).to be_a(Arel::Nodes::NotEqual)
    end

    it "skips blank expressions" do
      result = subject.arel_or_expressions(expr_a, nil, expr_b)

      expect(result).to be_a(Arel::Nodes::Grouping)
      expect(result.expr).to be_a(Arel::Nodes::Or)
    end

    it "skips blank yielded expressions" do
      values = ["a", nil, "b"]
      result = subject.arel_or_expressions(*values) do |val|
        subject.arel_table[:content].eq(val) if val.present?
      end

      expect(result).to be_a(Arel::Nodes::Grouping)
      expect(result.expr).to be_a(Arel::Nodes::Or)
    end

    it "produces a Grouping wrapping an Or node for multiple expressions" do
      result = subject.arel_or_expressions(expr_a, expr_b)

      expect(result).to be_a(Arel::Nodes::Grouping)
      expect(result.expr).to be_a(Arel::Nodes::Or)
    end

    it "chains multiple expressions together" do
      result = subject.arel_or_expressions(expr_a, expr_b, expr_c)

      expect(result).to be_a(Arel::Nodes::Grouping)
      expect(result.expr).to be_a(Arel::Nodes::Or)
    end

    it "supports a block for transforming expressions" do
      result = subject.arel_or_expressions(:content, :created_at) do |attr|
        subject.arel_table[attr].not_eq(nil)
      end

      expect(result).to be_a(Arel::Nodes::Grouping)
      expect(result.expr).to be_a(Arel::Nodes::Or)
    end
  end

  describe ".arel_attrify" do
    it "returns an Arel::Attributes::Attribute for a known column name" do
      result = subject.arel_attrify(:content)

      expect(result).to be_a(Arel::Attributes::Attribute)
    end

    it "returns Arel::Attributes::Attribute unchanged" do
      attr = subject.arel_table[:content]
      result = subject.arel_attrify(attr)

      expect(result).to equal(attr)
    end

    it "returns an Arel::Nodes::SqlLiteral for dotted names" do
      result = subject.arel_attrify("widgets.content")

      expect(result).to be_a(Arel::Nodes::SqlLiteral)
    end

    it "raises TypeError for unknown formats" do
      expect { subject.arel_attrify(123) }.to raise_error(TypeError, /Don't know how to turn/)
    end
  end
end
