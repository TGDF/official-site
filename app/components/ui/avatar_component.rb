# frozen_string_literal: true

module Ui
  # A round picture of a person or the site. `src:` is a URL, or a callable that takes a pixel
  # size and returns the URL for it; the callable lets the avatar ask for its 2x source as well.
  # Without a picture it draws the site's mark, a dot on the primary colour. It is phrasing
  # content, so it may sit in a button.
  class AvatarComponent < ViewComponent::Base
    include LooksHelper

    # The pixel size of the `size-avatar` token, for the image source it asks for.
    SIZE = 32

    def initialize(src: nil, **html)
      super()
      @src = src
      @html = html
    end

    def call
      if @src
        tag.span(**@html, class: look(:avatar, class: @html[:class])) do
          image_tag(source(SIZE), srcset:, alt: "", width: SIZE, height: SIZE, class: look(:avatar, :image))
        end
      else
        tag.span(tag.span(class: look(:avatar, :mark)), **@html, class: class_names(look(:avatar, class: @html[:class]), look(:avatar, :fallback)))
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
