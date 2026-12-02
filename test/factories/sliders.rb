# frozen_string_literal: true

FactoryBot.define do
  factory :slider do
    image do
      Rack::Test::UploadedFile.new(
        Rails.root.join('test/fixtures/files/TGDF.png'),
        'image/jpeg'
      )
    end
  end
end
