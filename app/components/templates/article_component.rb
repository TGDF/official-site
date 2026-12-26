# frozen_string_literal: true

module Templates
  # A page reading one article, given as content over the foot of its Hero, above its related entries.
  class ArticleComponent < ViewComponent::Base
    include LooksHelper

    # The related entries, given as content, under their title.
    class RelatedComponent < ViewComponent::Base
      def initialize(title:)
        super()
        @title = title
      end

      def call
        safe_join([ render(Ui::SectionHeaderComponent.new(title: @title, level: 2)), content ])
      end
    end

    renders_one :hero, "HeroComponent"
    renders_one :related, RelatedComponent

    def call
      # The content runs first, as it is where a caller fills the slots.
      article = content
      safe_join([ hero, tag.div(safe_join([ article, aside ].compact), class: look(:article)) ].compact)
    end

    private

    def aside = (tag.aside(related, class: look(:article, :related)) if related?)
  end
end
