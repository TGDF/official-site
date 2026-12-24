# frozen_string_literal: true

module Ui
  # A round picture of a person. `src:` is a URL, or a callable that takes a pixel size and returns
  # the URL for it; the callable lets the avatar ask for its 2x source as well. It is phrasing
  # content, so it may sit in a button.
  class AvatarComponent < ViewComponent::Base
    include LooksHelper

    # The pixel size of the `size-avatar` token, for the image source it asks for.
    SIZE = 32

    def initialize(src:, **html)
      super()
      @src = src
      @html = html
    end

    def call
      tag.span(**@html, class: look(:avatar, class: @html[:class])) do
        image_tag(source(SIZE), srcset:, alt: "", width: SIZE, height: SIZE, class: look(:avatar, :image))
      end
    end

    private

    def source(size)
      @src.respond_to?(:call) ? @src.call(size) : @src
    end

    def srcset
      { source(SIZE * 2) => "2x" } if @src.respond_to?(:call)
    end
  end
end
