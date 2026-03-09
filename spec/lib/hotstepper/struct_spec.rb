# frozen_string_literal: true

RSpec.describe Hotstepper::Struct do
  describe "with a test struct" do
    let(:instance) { TestStruct.new("foo" => "hello", "bar" => nil) }

    subject { instance }

    it "allows us to create a struct with defaults" do
      is_expected.to have_attributes(foo: "hello", bar: 0)
    end

    describe "#deconstruct_keys" do
      it "returns a hash of the struct's attributes" do
        instance => { foo: }

        expect(foo).to eq("hello")
      end

      it "raises an error if you try to deconstruct with unknown keys" do
        expect { instance => { baz: } }.to raise_error(NoMethodError, /undefined method 'baz'/)
      end
    end

    describe "#slice" do
      it "returns a hash of the specified attributes" do
        expect(instance.slice(:foo)).to eq({ foo: "hello" })
      end

      it "raises an error if you try to slice an unknown attribute" do
        expect { instance.slice(:baz) }.to raise_error(NoMethodError, /undefined method 'baz'/)
      end
    end
  end
end
