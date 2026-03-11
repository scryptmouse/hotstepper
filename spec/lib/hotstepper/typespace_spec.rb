# frozen_string_literal: true

RSpec.describe Hotstepper::Typespace do
  describe ".ClassOrSubclass" do
    let(:type) { described_class.ClassOrSubclass(String) }

    it "accepts the exact class" do
      expect(type[ActiveSupport::StringInquirer]).to eq(ActiveSupport::StringInquirer)
      expect(type[String]).to eq(String)
    end

    it "requires a class or module" do
      expect do
        described_class.ClassOrSubclass(123)
      end.to raise_error(ArgumentError, /Expected a class or module/)
    end
  end

  describe "Email" do
    let(:type) { described_class::Email }

    it "accepts valid email addresses" do
      expect(type["test@example.com"]).to eq("test@example.com")
    end
  end

  describe ".InstanceOrClass" do
    let(:type) { described_class.InstanceOrClass(String) }

    it "accepts instances of the class" do
      expect(type["hello"]).to eq("hello")
    end

    it "accepts subclasses of the class" do
      expect(type[ActiveSupport::StringInquirer]).to eq(ActiveSupport::StringInquirer)
    end

    it "requires a class" do
      expect do
        described_class.InstanceOrClass(123)
      end.to raise_error(ArgumentError, /Expected a class/)
    end
  end

  describe "InstanceOf" do
    let(:type) { described_class.InstanceOf("String") }

    it "accepts instances of the class with the correct name" do
      expect(type["hello"]).to eq("hello")
    end

    it "rejects instances of classes with the wrong name" do
      expect do
        type[123]
      end.to raise_error(Dry::Types::ConstraintError)
    end
  end

  describe ".ModelInstance" do
    let(:type) { described_class.ModelInstance("Widget") }

    it "accepts model classes with the correct name" do
      widget = Widget.new

      expect(type[widget]).to eq(widget)
    end
  end

  describe "Operation" do
    let(:type) { described_class::Operation }

    it "accepts any callable" do
      operation = -> { "I'm an operation!" }

      expect(type[operation]).to eq(operation)
    end
  end

  describe "Pathname" do
    let(:type) { described_class::Pathname }

    it "coerces strings to Pathname objects" do
      expect(type["/tmp/file.txt"]).to eq(Pathname.new("/tmp/file.txt"))
    end

    it "passes through Pathname objects unchanged" do
      path = Pathname.new("/tmp/file.txt")

      expect(type[path]).to be(path)
    end

    it "raises an error for invalid input" do
      expect { type[123] }.to raise_error(Dry::Types::ConstraintError)
    end
  end

  it "cannot be included, only extended" do
    expect do
      Module.new.include(described_class)
    end.to raise_error(TypeError, /use #extend/)
  end
end
