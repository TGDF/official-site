# frozen_string_literal: true

module Ui
  # A full-width strip in the primary colour. Controls on it ring in its foreground colour.
  class BandComponent < ViewComponent::Base
    def initialize(tag: :div, **html)
      super()
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, content, **@html, class: class_names("bg-primary text-primary-foreground break-words focus-inverse", @html[:class]))
    end
  end
end
