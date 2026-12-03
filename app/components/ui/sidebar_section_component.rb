# frozen_string_literal: true

module Ui
  # A labelled run of sidebar entries; the Sidebar's navigation spaces it from its siblings.
  class SidebarSectionComponent < ViewComponent::Base
    def initialize(label:)
      super()
      @label = label
    end

    def call
      tag.div(class: "flex flex-col gap-0.5") do
        tag.div(@label, class: "px-2.5 py-1 text-xs font-medium tracking-wide text-muted-foreground uppercase") + content
      end
    end
  end
end
