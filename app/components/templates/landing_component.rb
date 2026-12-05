# frozen_string_literal: true

module Templates
  # A front page: sections one after another, each in the page's container unless it runs the
  # full width, such as a band or a slider. A page whose sections carry no h1 names itself with a
  # visually hidden one through `title:`.
  class LandingComponent < ViewComponent::Base
    # One section of the page, in the container or across the full width.
    class SectionComponent < ViewComponent::Base
      WIDTHS = { contained: "container mx-auto px-4", full: nil }.freeze

      def initialize(width: :contained)
        super()
        @width = width
      end

      def call
        tag.div(content, class: WIDTHS.fetch(@width))
      end
    end

    renders_many :sections, SectionComponent

    def initialize(title: nil)
      super()
      @title = title
    end

    def call
      heading = render(Ui::HeadingComponent.new(level: 1, visibility: :visually_hidden)) { @title } if @title
      safe_join([ heading, *sections ].compact)
    end
  end
end
