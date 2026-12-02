# frozen_string_literal: true

FactoryBot.define do
  factory :sponsor do
    name { Faker::Name.name }
    logo { fixture_file("TGDF.png") }
    level { association :sponsor_level }
  end
end
