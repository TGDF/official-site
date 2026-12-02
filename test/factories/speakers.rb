# frozen_string_literal: true

FactoryBot.define do
  factory :speaker do
    name { Faker::Name.name }
    description { Faker::Lorem.paragraph }
    avatar { fixture_file("Aotoki.jpg") }

    trait :without_avatar do
      avatar { nil }

      to_create do |instance|
        instance.save(validate: false)
      end
    end
  end
end
