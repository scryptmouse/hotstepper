# frozen_string_literal: true

RSpec.describe Hotstepper::Models::WhereMatches do
  subject { Widget }

  describe ".where_matches" do
    it "returns an ActiveRecord::Relation" do
      expect(subject.where_matches(content: "hello")).to be_a(ActiveRecord::Relation)
    end

    it "generates a LIKE condition" do
      sql = subject.where_matches(content: "hello").to_sql

      expect(sql).to match(/LIKE/i)
      expect(sql).to include("hello")
    end

    it "skips blank values and returns an unfiltered relation" do
      blank_result = subject.where_matches(content: "")
      all_result   = subject.all

      expect(blank_result.to_sql).to eq(all_result.to_sql)
    end

    it "skips nil values" do
      blank_result = subject.where_matches(content: nil)

      expect(blank_result.to_sql).to eq(subject.all.to_sql)
    end

    context "with _wildcard: :both" do
      it "wraps the value in leading and trailing wildcards" do
        sql = subject.where_matches(content: "hello", _wildcard: :both).to_sql

        expect(sql).to include("%hello%")
      end
    end

    context "with _wildcard: :start" do
      it "prepends a leading wildcard" do
        sql = subject.where_matches(content: "hello", _wildcard: :start).to_sql

        expect(sql).to include("%hello")
        expect(sql).not_to include("hello%")
      end
    end

    context "with _wildcard: :end" do
      it "appends a trailing wildcard" do
        sql = subject.where_matches(content: "hello", _wildcard: :end).to_sql

        expect(sql).to include("hello%")
        expect(sql).not_to match(/%hello[^%]/)
      end
    end

    context "with _wildcard: false" do
      it "does not add any wildcards" do
        sql = subject.where_matches(content: "hello", _wildcard: false).to_sql

        expect(sql).not_to include("%")
        expect(sql).to include("hello")
      end
    end

    context "with _escape: true (default)" do
      it "escapes % in the value" do
        sql = subject.where_matches(content: "50%off", _escape: true).to_sql

        expect(sql).to include("50\\%off")
      end

      it "escapes _ in the value" do
        sql = subject.where_matches(content: "some_thing", _escape: true).to_sql

        expect(sql).to include("some\\_thing")
      end
    end

    context "with _escape: false" do
      it "does not escape special characters" do
        sql = subject.where_matches(content: "50%off", _escape: false).to_sql

        expect(sql).to include("50%off")
        expect(sql).not_to include("50\\%off")
      end
    end

    context "with multiple pairs" do
      it "applies AND conditions by default" do
        sql = subject.where_matches(content: "hello", created_at: "2024").to_sql

        expect(sql.scan(/LIKE/i).size).to eq(2)
        expect(sql).not_to match(/ OR /i)
      end

      context "with _or: true" do
        it "joins additional pairs with OR" do
          sql = subject.where_matches(content: "hello", created_at: "2024", _or: true).to_sql

          expect(sql).to match(/ OR /i)
        end
      end
    end

    context "with an array of values" do
      it "generates OR conditions across all values" do
        sql = subject.where_matches(content: %w[foo bar]).to_sql

        expect(sql).to match(/ OR /i)
        expect(sql).to include("foo")
        expect(sql).to include("bar")
      end
    end
  end

  describe ".where_like" do
    it "defaults to :both wildcard" do
      sql = subject.where_like(content: "hello").to_sql

      expect(sql).to include("%hello%")
    end

    it "accepts an explicit _wildcard override" do
      sql = subject.where_like(content: "hello", _wildcard: :end).to_sql

      expect(sql).to include("hello%")
      expect(sql).not_to match(/%hello[^%]/)
    end
  end

  describe ".where_contains" do
    it "wraps the value in leading and trailing wildcards" do
      sql = subject.where_contains(content: "hello").to_sql

      expect(sql).to include("%hello%")
    end
  end

  describe ".where_begins_like" do
    it "appends a trailing wildcard only" do
      sql = subject.where_begins_like(content: "hello").to_sql

      expect(sql).to include("hello%")
      expect(sql).not_to match(/%hello[^%]/)
    end
  end

  describe ".where_ends_like" do
    it "prepends a leading wildcard only" do
      sql = subject.where_ends_like(content: "hello").to_sql

      expect(sql).to include("%hello")
      expect(sql).not_to match(/hello%/)
    end
  end
end
