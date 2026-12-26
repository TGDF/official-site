# frozen_string_literal: true

module Templates
  # A page reading one article, given as content, above its related entries.
  class ArticleComponent < ViewComponent::Base
    include LooksHelper

    # The related entries under their title. The list, given as content, shows only when it holds
    # an entry; the title stays.
    class RelatedComponent < ViewComponent::Base
      include LooksHelper

      def initialize(title:)
        super()
        @title = title
      end

      def call
        heading = render(Ui::SectionHeaderComponent.new(title: @title, level: 2))
        return heading if content.blank?

        heading + tag.div(content, class: look(:article, :related_list))
      end
    end

    renders_one :related, RelatedComponent

    def call
      tag.div(class: look(:article)) do
        safe_join([ content, (tag.aside(related, class: look(:article, :related)) if related?) ].compact)
      end
    end
  end
end
