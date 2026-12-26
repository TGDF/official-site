# frozen_string_literal: true

module Ui
  # What a page says first, on a brand panel laid over the foot of the slides before it, from the page's edge
  # on. The panel is as wide as its content from md; on a phone it runs almost the full width.
  class CalloutComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tag: :div, **html)
      super()
      @tag = tag
      @html = html
    end

    def call
      content_tag(@tag, **@html, class: look(:callout, class: @html[:class])) do
        render(SurfaceComponent.new(variant: :brand, class: look(:callout, :panel))) { content }
      end
    end
  end
end
