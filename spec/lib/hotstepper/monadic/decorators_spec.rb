# frozen_string_literal: true

RSpec.describe Hotstepper::Monadic::Decorators do
  let!(:widget) { FactoryBot.create(:widget) }

  it "must be extended by the including class" do
    expect do
      Module.new.include(described_class)
    end.to raise_error(RuntimeError, /meant to be extended/)
  end

  describe ".monadic_operation!" do
    it "defines a monadic operation method", :aggregate_failures do
      expect(widget.test_monadic_operation("match")).to succeed.with("match")
      expect(widget.test_monadic_operation("no match")).to monad_fail.with("no match")

      expect do
        expect(widget.test_monadic_operation!("match")).to eq "match"
      end.to execute_safely

      expect do
        widget.test_monadic_operation!("no match")
      end.to raise_error(Dry::Monads::UnwrapError)
    end
  end

  describe ".monadic_matcher!" do
    it "defines a monadic matcher method", :aggregate_failures do
      expect(widget.test_monadic_matcher("match")).to succeed.with("match")
      expect(widget.test_monadic_matcher("no match")).to monad_fail.with("no match")

      expect do |b|
        widget.test_monadic_matcher("match") do |m|
          m.success(&b)

          m.failure {}
        end
      end.to yield_with_args("match")

      expect do |b|
        widget.test_monadic_matcher("no match") do |m|
          m.success {}

          m.failure(&b)
        end
      end.to yield_with_args("no match")
    end
  end

  describe ".monadic_validator!" do
    it "defines a monadic validator method", :aggregate_failures do
      expect(widget.test_monadic_validator("match")).to succeed.with(a_kind_of(Dry::Monads::List))

      expect(widget.test_monadic_validator("no match")).to monad_fail.with(a_kind_of(Dry::Monads::List))

      expect do |b|
        expect(widget.test_monadic_validator!("match", &b)).to be_nil
      end.not_to yield_control

      expect do |b|
        widget.test_monadic_validator!("no match", &b)
      end.to yield_successive_args("no match", "no match")
    end
  end
end
