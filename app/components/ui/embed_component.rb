# frozen_string_literal: true

module Ui
  # A video, a stream or a form from another site, in a frame across its container. A video keeps
  # its 16:9 ratio; a form is as tall as its content, which the embedded page reports through the
  # `--embed-height` property, starting from `height:` in pixels. As it grows to its content, a form
  # never scrolls inside its frame, and its 1px width stretched by `min-w-full` keeps iOS Safari from
  # widening the frame to the form's own width. A video sits in a rounded frame; a form's page draws
  # its own surface, often across the page, so its frame has no corners.
  class EmbedComponent < ViewComponent::Base
    BASE = "block border-0"
    KINDS = { video: "w-full aspect-video min-h-75 rounded-surface", form: "w-px min-w-full h-(--embed-height) rounded-none" }.freeze

    def initialize(src:, title:, kind: :video, height: nil, **html)
      super()
      @src = src
      @title = title
      @kind = kind
      @height = height
      @html = html
    end

    def call
      tag.iframe(**@html, src: @src, title: @title, allowfullscreen: @kind == :video || nil, scrolling: ("no" if @kind == :form), style: height_style,
                          class: class_names(BASE, KINDS.fetch(@kind), @html[:class]))
    end

    private

    def height_style
      "--embed-height: #{@height}px" if @height
    end
  end
end
