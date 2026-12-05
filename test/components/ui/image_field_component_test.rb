# frozen_string_literal: true

require "test_helper"

module Ui
  class ImageFieldComponentTest < ViewComponent::TestCase
    test "draws the attached image at its variant's size above the remove control" do
      speaker = speakers(:speaker)
      speaker.avatar.attach(io: file_fixture("Aotoki.jpg").open, filename: "Aotoki.jpg")
      render_inline(ImageFieldComponent.new(record: speaker, field: :avatar, variant: :v1)) do |field|
        field.with_remove { "Remove" }
        "File input"
      end

      assert_selector "div.flex-col.gap-related.items-start > img[width='270'][height='270']"
      assert_text "Remove"
    end

    test "shows only the file input without an attachment" do
      render_inline(ImageFieldComponent.new(record: Speaker.new, field: :avatar, variant: :v1)) do |field|
        field.with_remove { "Remove" }
        "File input"
      end

      assert_no_selector "img"
      assert_no_text "Remove"
      assert_text "File input"
    end
  end
end
