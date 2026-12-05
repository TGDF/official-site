# frozen_string_literal: true

module Templates
  # A page reading one article, given as content, beside its related entries: side by side on
  # large screens, the related entries below the article on smaller ones.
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
        heading = render(Ui::HeadingComponent.new(level: 2, role: :title)) { @title }
        return heading if content.blank?

        heading + tag.div(content, class: look(:article, :related_list))
      end
    end

    renders_one :related, RelatedComponent

    def call
      tag.div(class: look(:article)) do
        safe_join([ tag.div(content, class: look(:article, :main)), (tag.aside(related, class: look(:article, :aside)) if related?) ].compact)
      end
    end
  end
end
