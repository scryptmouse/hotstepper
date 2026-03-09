# frozen_string_literal: true

class TestStruct < Hotstepper::Struct
  attribute :foo, Types::String
  attribute? :bar, Types::Integer.default(0)
end
