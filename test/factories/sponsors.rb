# frozen_string_literal: true

FactoryBot.define do
  factory :sponsor do
    name { Faker::Name.name }
    logo do
      Rack::Test::UploadedFile.new(
        Rails.root.join("test/fixtures/files/TGDF.png"),
        "image/jpeg"
      )
    end
    level { association :sponsor_level }
  end
end
