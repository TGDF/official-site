# frozen_string_literal: true

require "test_helper"

module Ui
  class FileInputComponentTest < ViewComponent::TestCase
    test "renders the file input with a bordered button and no outer margin" do
      render_inline(FileInputComponent.new(object_name: :speaker, method: :avatar))

      assert_selector "input[type=file]#speaker_avatar.file\\:border.file\\:border-input"
      assert_no_selector "input[class*='mt-']"
    end

    test "draws its button in the destructive colour when the attribute is invalid" do
      speaker = Speaker.new
      speaker.errors.add(:avatar, :blank)
      render_inline(FileInputComponent.new(object_name: :speaker, method: :avatar, object: speaker))

      assert_selector "input[type=file][aria-invalid=true].aria-invalid\\:file\\:border-destructive"
    end
  end
end
