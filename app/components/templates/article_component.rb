# frozen_string_literal: true

module Templates
  # A page reading one article, given as content, beside its related entries: side by side on
  # large screens, the related entries below the article on smaller ones.
  class ArticleComponent < ViewComponent::Base
    renders_one :related

    def call
      tag.div(class: "container mx-auto my-8 flex flex-col gap-8 px-4 lg:flex-row") do
        safe_join([ tag.div(content, class: "lg:basis-2/3"), (tag.aside(related, class: "flex flex-col gap-6 lg:basis-1/3") if related?) ].compact)
      end
    end
  end
end
