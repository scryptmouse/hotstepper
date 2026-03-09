# frozen_string_literal: true

RSpec.describe Hotstepper::Typing do
  let!(:mod_type) do
    Hotstepper::Testing::Typing::Interface
  end

  let!(:foo_type) do
    Hotstepper::Testing::Typing::Foo
  end

  let!(:bar_type) { Hotstepper::Testing::Typing::Bar }

  let(:foo) { foo_type.new }
  let(:bar) { bar_type.new }

  it "defines proper type hierarchy", :aggregate_failures do
    expect(foo).to match(foo_type::Type).and(match(mod_type::Type))
    expect(bar).to match(mod_type::Type).and(match(foo_type::Type)).and(match(bar_type::Type))
    expect(foo).not_to match(bar_type::Type)
  end

  it "raises an error when trying to extend on a class" do
    expect do
      Class.new.extend(described_class)
    end.to raise_error(TypeError, /use #include for classes/)
  end
end
