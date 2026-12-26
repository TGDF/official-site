# frozen_string_literal: true

module Ui
  # A labelled run of sidebar entries, ruled off from the entries above it.
  class SidebarSectionComponent < ViewComponent::Base
    include LooksHelper

    def initialize(label:)
      super()
      @label = label
    end

    def call
      tag.div(class: look(:sidebar, :section)) do
        safe_join([ render(Ui::SeparatorComponent.new(class: look(:sidebar, :section_rule))),
                    tag.div(@label, class: look(:sidebar, :section_label)), content ])
      end
    end
  end
end
