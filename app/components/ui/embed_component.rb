# frozen_string_literal: true

module Ui
  # A video, a stream or a form from another site, in a frame across its container. A video keeps
  # its 16:9 ratio; a form is as tall as its content, which the embedded page reports through the
  # `--embed-height` property, starting from `height:` in pixels.
  class EmbedComponent < ViewComponent::Base
    BASE = "block w-full rounded-surface border-0"
    KINDS = { video: "aspect-video min-h-75", form: "h-(--embed-height)" }.freeze

    def initialize(src:, title:, kind: :video, height: nil, **html)
      super()
      @src = src
      @title = title
      @kind = kind
      @height = height
      @html = html
    end

    def call
      tag.iframe(**@html, src: @src, title: @title, allowfullscreen: @kind == :video || nil, style: height_style,
                          class: class_names(BASE, KINDS.fetch(@kind), @html[:class]))
    end

    private

    def height_style
      "--embed-height: #{@height}px" if @height
    end
  end
end
