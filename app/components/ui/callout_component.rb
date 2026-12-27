# frozen_string_literal: true

module Ui
  # What a page says first, on a brand panel laid over the foot of the slides before it, from the page's edge
  # on. The panel is as wide as its content from md; on a phone it runs almost the full width. `overlap:` is
  # how far it reaches up: `sm` over a picture, `md` into the plane of a Hero, which ends higher and shares its
  # colour, so the two never part at a zoomed size.
  class CalloutComponent < ViewComponent::Base
    include LooksHelper

    def initialize(tag: :div, overlap: :sm, **html)
      super()
      @tag = tag
      @overlap = overlap
      @html = html
    end

    def call
      content_tag(@tag, **@html, data: { page_transition_target: "hold", **@html.fetch(:data, {}) }, class: look(:callout, overlap: @overlap, class: @html[:class])) do
        render(SurfaceComponent.new(variant: :brand, class: look(:callout, :panel))) { content }
      end
    end
  end
end
