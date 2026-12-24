# frozen_string_literal: true

module Templates
  # A front page: sections one after another. A page whose sections carry no h1 names itself with
  # a visually hidden one through `title:`.
  class LandingComponent < ViewComponent::Base
    # One section of the page. `width:` places it: in the page's container, inset by the gutter
    # with the container inside, or across the full width, such as a strip or a slider. `rhythm:`
    # spaces it from its neighbours, so a page writes no margin. The section is the element `tag:`
    # names, with an `id:` and layout `class:` of its own, so an empty section takes its margin away.
    class SectionComponent < ViewComponent::Base
      include LooksHelper

      def initialize(width: :contained, rhythm: :none, tag: :div, **html)
        super()
        @axes = { width:, rhythm: }
        @tag = tag
        @html = html
      end

      def call
        inner = look(:landing, :inner, width: @axes[:width]).presence
        content_tag(@tag, inner ? tag.div(content, class: inner) : content,
                    **@html, class: look(:landing, **@axes, class: @html[:class]).presence)
      end
    end

    renders_many :sections, SectionComponent

    def initialize(title: nil)
      super()
      @title = title
    end

    def call
      heading = render(Ui::HeadingComponent.new(level: 1, role: :headline, visibility: :visually_hidden)) { @title } if @title
      safe_join([ heading, *sections ].compact)
    end
  end
end
