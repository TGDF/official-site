# frozen_string_literal: true

module Ui
  # The title of a part of a front page: a Ribbon hanging off the page's edge, a note beside it such as a
  # day's date, and a hatched rule filling the rest of the line. The ribbon draws the title in one
  # colour, whatever the year's.
  class SectionHeaderComponent < ViewComponent::Base
    include LooksHelper

    def initialize(title:, level:, note: nil, **html)
      super()
      @title = title
      @level = level
      @note = note
      @html = html
    end

    def call
      tag.div(**@html, class: look(:section_header, class: @html[:class])) do
        safe_join([ heading, note, render(Ui::SeparatorComponent.new(variant: :hatch, class: look(:section_header, :rule))) ].compact)
      end
    end

    private

    def heading
      render(Ui::HeadingComponent.new(level: @level, size: :md, class: look(:section_header, :title))) do
        render(Ui::RibbonComponent.new(size: :lg)) { @title }
      end
    end

    def note = (render(Ui::TextComponent.new(size: :sm)) { @note } if @note)
  end
end
