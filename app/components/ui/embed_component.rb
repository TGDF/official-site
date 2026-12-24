# frozen_string_literal: true

module Ui
  # A video, a stream or a form from another site, in a frame across its container. A video keeps
  # its 16:9 ratio and is never lower than Twitch lets its player be; a form is as tall as its content, which the embedded page reports through the
  # `--embed-height` property, starting from `height:` in pixels. As it grows to its content, a form
  # never scrolls inside its frame, and its one-pixel width stretched to the container keeps iOS
  # Safari from widening the frame to the form's own width.
  class EmbedComponent < ViewComponent::Base
    include LooksHelper

    # The least height Twitch documents for its player (https://dev.twitch.tv/docs/embed/video-and-clips/).
    VIDEO_MIN_HEIGHT = 300

    def initialize(src:, title:, kind: :video, height: nil, **html)
      super()
      @src = src
      @title = title
      @kind = kind
      @height = height
      @html = html
    end

    def call
      tag.iframe(**@html, src: @src, title: @title, allowfullscreen: @kind == :video || nil, scrolling: ("no" if @kind == :form), style: heights,
                          class: look(:embed, kind: @kind, class: @html[:class]))
    end

    private

    def heights
      @kind == :video ? "--embed-min-height: #{VIDEO_MIN_HEIGHT}px" : "--embed-height: #{@height}px"
    end
  end
end
