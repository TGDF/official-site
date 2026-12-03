# frozen_string_literal: true

module Ui
  # A round 32px picture of a person. `src:` is a URL, or a callable that takes a pixel size
  # and returns the URL for it; the callable lets the avatar ask for its 2x source as well.
  class AvatarComponent < ViewComponent::Base
    SIZE = 32

    def initialize(src:)
      super()
      @src = src
    end

    def call
      tag.span(class: "inline-block h-8 w-8 shrink-0 overflow-hidden rounded-full") do
        image_tag(source(SIZE), srcset:, alt: "", width: SIZE, height: SIZE, class: "block h-full w-full object-cover")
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
