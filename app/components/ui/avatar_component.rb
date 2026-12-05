# frozen_string_literal: true

module Ui
  # A round 32px picture of a person or the site. `src:` is a URL, or a callable that takes a pixel
  # size and returns the URL for it; the callable lets the avatar ask for its 2x source as well.
  # Without a picture it draws the site's mark, a dot on the primary colour. It is phrasing
  # content, so it may sit in a button.
  class AvatarComponent < ViewComponent::Base
    SIZE = 32
    BASE = "inline-flex size-8 shrink-0 items-center justify-center overflow-hidden rounded-full"
    FALLBACK = "bg-primary"
    MARK = "block size-3.5 rounded-full bg-primary-foreground"

    def initialize(src: nil)
      super()
      @src = src
    end

    def call
      if @src
        tag.span(class: BASE) do
          image_tag(source(SIZE), srcset:, alt: "", width: SIZE, height: SIZE, class: "block size-full object-cover")
        end
      else
        tag.span(tag.span(class: MARK), class: class_names(BASE, FALLBACK))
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
