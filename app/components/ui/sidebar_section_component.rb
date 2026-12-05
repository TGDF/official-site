# frozen_string_literal: true

module Ui
  # A labelled run of sidebar entries, its label a muted caption; the Sidebar's navigation spaces it
  # from its siblings.
  class SidebarSectionComponent < ViewComponent::Base
    def initialize(label:)
      super()
      @label = label
    end

    def call
      tag.div(class: "flex flex-col gap-1") do
        render(Ui::TextComponent.new(tag: :div, role: :caption, weight: :medium, class: "px-3 py-1")) { @label } + content
      end
    end
  end
end
