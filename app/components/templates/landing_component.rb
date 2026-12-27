# frozen_string_literal: true

module Templates
  # A front page: sections one after another. Its Hero names it; the home page, once led
  # by its slides, names itself with a visually hidden h1 through `title:`.
  class LandingComponent < ViewComponent::Base
    # One section of the page. `width:` places it: in the page's container, so every section shares
    # its edges, or across the full width, such as a strip or a slider. `spacing:` is the space above
    # and below it, so a page writes no margin. The section is the element `tag:` names, with an `id:`
    # and layout `class:` of its own, so an empty section takes its margin away.
    class SectionComponent < ViewComponent::Base
      include LooksHelper

      def initialize(width: :contained, spacing: :none, tag: :div, **html)
        super()
        @axes = { width:, spacing: }
        @tag = tag
        @html = html
      end

      def call
        content_tag(@tag, content, **@html, data: { page_transition_target: "part", **@html.fetch(:data, {}) }, class: look(:landing, **@axes, class: @html[:class]))
      end
    end

    renders_one :hero, "HeroComponent"
    renders_many :sections, SectionComponent

    def initialize(title: nil)
      super()
      @title = title
    end

    def call
      heading = render(Ui::HeadingComponent.new(level: 1, size: :lg, class: "sr-only")) { @title } if @title
      safe_join([ hero, heading, *sections ].compact)
    end
  end
end
