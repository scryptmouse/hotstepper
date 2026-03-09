# frozen_string_literal: true

FactoryBot.define do
  factory :whatsit do
    association(:widget)

    sequence(:label) { |n| "Whatsit #{n}" }
  end
end
