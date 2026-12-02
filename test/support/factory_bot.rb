# frozen_string_literal: true

# Factories attach the files under test/fixtures/files, typed by their extension as fixture_file_upload does.
module FixtureFileAttachment
  def fixture_file(name)
    Rack::Test::UploadedFile.new(Rails.root.join("test/fixtures/files", name), Marcel::MimeType.for(name:))
  end
end

FactoryBot::SyntaxRunner.include FixtureFileAttachment
