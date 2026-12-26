# frozen_string_literal: true

module Ui
  # The head of an admin page: its title as the page's h1, how many records the page holds, a description
  # under them, and the page's actions at the end of the row.
  class PageHeaderComponent < ViewComponent::Base
    include LooksHelper

    renders_many :actions, Ui::ButtonComponent

    def initialize(title:, description: nil, count: nil)
      super()
      @title = title
      @description = description
      @count = count
    end

    def call
      tag.div(class: look(:page_header)) do
        safe_join([ tag.div(safe_join([ title, description ].compact), class: look(:page_header, :text)), controls ].compact)
      end
    end

    private

    def title
      heading = render(Ui::HeadingComponent.new(level: 1, size: :lg)) { @title }
      return heading unless @count

      tag.div(heading + render(Ui::TextComponent.new(size: :md)) { t(".count", count: @count) }, class: look(:page_header, :title))
    end

    def description = (tag.p(@description, class: look(:page_header, :description)) if @description)

    def controls = (tag.div(safe_join(actions), class: look(:page_header, :actions)) if actions?)
  end
end
