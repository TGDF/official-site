# frozen_string_literal: true

require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include ActionDispatch::TestProcess::FixtureFile
  include Devise::Test::IntegrationHelpers
  include System::AdminSession
  include System::Navigation
  include System::Forms
  include RichTextInputHelper

  driven_by :rack_test
end
