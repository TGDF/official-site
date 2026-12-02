# frozen_string_literal: true

FactoryBot.define do
  factory :game do
    name { Faker::Name.name }
    description { Faker::Lorem.paragraph }
    team { Faker::Name.name }
    thumbnail { fixture_file("TGDF.png") }
  end
end
