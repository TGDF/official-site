# frozen_string_literal: true

require "test_helper"

module Ui
  class FileInputComponentTest < ViewComponent::TestCase
    test "renders the file input" do
      render_inline(FileInputComponent.new(object_name: :speaker, method: :avatar))

      assert_selector "input[type=file]#speaker_avatar.text-sm"
    end
  end
end
