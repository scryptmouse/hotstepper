# frozen_string_literal: true

RSpec.describe Hotstepper::Monadic do
  let(:trustworthy_resultifier) { Monadifier.new("error") }
  let(:untrustworthy_resultifier) { Monadifier.new("error", trustworthy: false) }
  let(:trustworthy_maybe) { Monadifier.new("error", mode: :maybe) }
  let(:untrustworthy_maybe) { Monadifier.new("error", mode: :maybe, trustworthy: false) }
  let(:trustworthy_validator) { Monadifier.new("error", mode: :validated) }
  let(:untrustworthy_validator) { Monadifier.new("error", mode: :validated, trustworthy: false) }

  describe ".to_maybe" do
    it "wraps non-monadic values in a Some", :aggregate_failures do
      expect(described_class.to_maybe(42)).to eq(Dry::Monads.Some(42))
      expect(described_class.to_maybe { "foo" }).to eq(Dry::Monads.Some("foo"))
      expect(described_class.to_maybe(trustworthy_resultifier)).to eq(Dry::Monads.None())
      expect(described_class.to_maybe(untrustworthy_resultifier)).to eq(Dry::Monads.Some(untrustworthy_resultifier))
      expect(described_class.to_maybe(trustworthy_maybe)).to eq(Dry::Monads.Some("error"))
      expect(described_class.to_maybe(untrustworthy_maybe)).to eq(Dry::Monads.Some(untrustworthy_maybe))
      expect(described_class.to_maybe(trustworthy_validator)).to eq(Dry::Monads.None())
      expect(described_class.to_maybe(untrustworthy_validator)).to eq(Dry::Monads::Some(untrustworthy_validator))
    end

    it "passes through monadic values unchanged", :aggregate_failures do
      expect(described_class.to_maybe(Dry::Monads.Some(42))).to eq(Dry::Monads.Some(42))
      expect(described_class.to_maybe(Dry::Monads.None())).to eq(Dry::Monads.None())
    end

    it "coerces invalids and failures to Nones", :aggregate_failures do
      expect(described_class.to_maybe(Dry::Monads.Invalid("reason"))).to eq(Dry::Monads.None())
      expect(described_class.to_maybe(Dry::Monads.Failure("reason"))).to eq(Dry::Monads.None())
    end
  end

  describe ".to_result" do
    it "wraps non-monadic values in a Success", :aggregate_failures do
      expect(described_class.to_result(42)).to eq(Dry::Monads.Success(42))
      expect(described_class.to_result { "foo" }).to eq(Dry::Monads.Success("foo"))
      expect(described_class.to_result(trustworthy_resultifier)).to eq(Dry::Monads.Failure("error"))
      expect(described_class.to_result(untrustworthy_resultifier)).to eq(Dry::Monads.Success(untrustworthy_resultifier))
      expect(described_class.to_result(trustworthy_maybe)).to eq(Dry::Monads.Success("error"))
      expect(described_class.to_result(untrustworthy_maybe)).to eq(Dry::Monads::Success(untrustworthy_maybe))
      expect(described_class.to_result(trustworthy_validator)).to eq(Dry::Monads.Failure("error"))
      expect(described_class.to_result(untrustworthy_validator)).to eq(Dry::Monads::Success(untrustworthy_validator))
    end

    it "passes through monadic values unchanged", :aggregate_failures do
      expect(described_class.to_result(Dry::Monads.Success(42))).to eq(Dry::Monads.Success(42))
      expect(described_class.to_result(Dry::Monads.Failure("error"))).to eq(Dry::Monads.Failure("error"))
    end

    it "coerces nones and invalids to failures", :aggregate_failures do
      expect(described_class.to_result(Dry::Monads.None())).to eq(Dry::Monads.Failure())
      expect(described_class.to_result(Dry::Monads.Invalid("reason"))).to eq(Dry::Monads.Failure("reason"))
    end
  end

  describe ".to_validated" do
    it "wraps non-monadic values in a success", :aggregate_failures do
      expect(described_class.to_validated(42)).to eq(Dry::Monads.Valid(42))
      expect(described_class.to_validated { "foo" }).to eq(Dry::Monads.Valid("foo"))
      expect(described_class.to_validated(trustworthy_resultifier)).to eq(Dry::Monads.Invalid("error"))
      expect(described_class.to_validated(untrustworthy_resultifier)).to eq(Dry::Monads.Valid(untrustworthy_resultifier))
      expect(described_class.to_validated(trustworthy_maybe)).to eq(Dry::Monads.Valid("error"))
      expect(described_class.to_validated(untrustworthy_maybe)).to eq(Dry::Monads.Valid(untrustworthy_maybe))
      expect(described_class.to_validated(trustworthy_validator)).to eq(Dry::Monads.Invalid("error"))
      expect(described_class.to_validated(untrustworthy_validator)).to eq(Dry::Monads.Valid(untrustworthy_validator))
    end

    it "passes through monadic values unchanged", :aggregate_failures do
      expect(described_class.to_validated(Dry::Monads.Valid(42))).to eq(Dry::Monads.Valid(42))
      expect(described_class.to_validated(Dry::Monads.Invalid("error"))).to eq(Dry::Monads.Invalid("error"))
    end

    it "coerces nones and failures to invalids", :aggregate_failures do
      expect(described_class.to_validated(Dry::Monads.None())).to eq(Dry::Monads.Invalid(:none))
      expect(described_class.to_validated(Dry::Monads.Failure("reason"))).to eq(Dry::Monads.Invalid("reason"))
    end
  end
end
