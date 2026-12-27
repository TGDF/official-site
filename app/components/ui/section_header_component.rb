# frozen_string_literal: true

module Ui
  # The title of a part of a front page: a Ribbon hanging off the page's edge, a note beside it such as a
  # day's date, and a hatched rule filling the rest of the line. The ribbon draws the title in one
  # colour, whatever the year's. `rule: :narrow` leaves the rule out from lg, where the title stands beside
  # its content.
  class SectionHeaderComponent < ViewComponent::Base
    include LooksHelper

    def initialize(title:, level:, note: nil, rule: :always, **html)
      super()
      @title = title
      @level = level
      @note = note
      @axes = { rule: }
      @html = html
    end

    def call
      tag.div(**@html, data: { page_transition_target: "part", **@html.fetch(:data, {}) }, class: look(:section_header, **@axes, class: @html[:class])) do
        safe_join([ heading, note, render(Ui::SeparatorComponent.new(variant: :hatch, class: look(:section_header, :rule, **@axes))) ].compact)
      end
    end

    private

    def heading
      render(Ui::HeadingComponent.new(level: @level, size: :md, class: look(:section_header, :title, **@axes))) do
        render(Ui::RibbonComponent.new(size: :lg)) { @title }
      end
    end

    def note = (render(Ui::TextComponent.new(size: :sm)) { @note } if @note)
  end
end
