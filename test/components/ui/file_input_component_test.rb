# frozen_string_literal: true

require "test_helper"

module Ui
  class FileInputComponentTest < ViewComponent::TestCase
    test "renders the ui-sdk file input named for the attribute, opened by a bordered button" do
      render_inline(FileInputComponent.new(object_name: :speaker, method: :avatar))

      assert_selector "ui-file-input[name='speaker[avatar]'] ui-file-input-trigger > button#speaker_avatar[type=button].border.border-input"
    end

    test "lists the chosen file's name after the button" do
      render_inline(FileInputComponent.new(object_name: :speaker, method: :avatar))

      assert_selector "ui-file-input-trigger + ui-file-input-list template", visible: :all
    end

    test "draws its button in the destructive colour when invalid" do
      render_inline(FileInputComponent.new(object_name: :speaker, method: :avatar, aria: { invalid: true }))

      assert_selector "button[aria-invalid=true].aria-invalid\\:border-destructive"
    end
  end
end
