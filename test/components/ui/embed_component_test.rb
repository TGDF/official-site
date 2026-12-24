# frozen_string_literal: true

require "test_helper"

module Ui
  class EmbedComponentTest < ViewComponent::TestCase
    test "frames a video at 16:9 across its container, full screen allowed" do
      render_inline(EmbedComponent.new(src: "https://player.example/1", title: "Stream", id: "stream"))

      assert_selector "iframe#stream[src='https://player.example/1'][title='Stream'][allowfullscreen]:not([scrolling]).aspect-video.w-full.min-h-\\(--embed-min-height\\)[style='--embed-min-height: 300px']"
    end

    test "frames a form as tall as the height its page reports" do
      render_inline(EmbedComponent.new(src: "https://form.example/1", title: "Apply", kind: :form, height: 539))

      assert_selector "iframe[title='Apply'][style='--embed-height: 539px'][scrolling=no].h-\\(--embed-height\\).min-w-full:not([allowfullscreen]):not(.aspect-video)"
    end

    test "changes only the box with the kind" do
      video = embed_classes(kind: :video)
      form = embed_classes(kind: :form)

      assert_equal video - look(:embed, kind: :video).split, form - look(:embed, kind: :form).split
    end

    private

    # The classes the registry gives a look, as the component asks for them.
    def look(...) = ApplicationController.helpers.look(...)

    def embed_classes(**)
      render_inline(EmbedComponent.new(src: "/", title: "Embed", **)).at_css("iframe")[:class].split
    end
  end
end
