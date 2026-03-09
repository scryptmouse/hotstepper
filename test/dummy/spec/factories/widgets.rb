# frozen_string_literal: true

FactoryBot.define do
  factory :widget do
    sequence(:name) { |n| "Widget #{n}" }
    sequence(:content) { |n| "Widget content #{n}" }
  end
end
