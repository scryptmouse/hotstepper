# frozen_string_literal: true

RSpec.describe Hotstepper::Monadic::DoFor do
  let!(:do_for_class) do
    Hotstepper::Testing::DoFor
  end

  it "properly catches post-defined methods to add the do logic" do
    expect(do_for_class.new.do_method).to succeed.with("tried")
  end
end
