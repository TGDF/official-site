# frozen_string_literal: true

module Ui
  # A labelled run of sidebar entries, its label a muted caption; the Sidebar's navigation spaces it
  # from its siblings.
  class SidebarSectionComponent < ViewComponent::Base
    include LooksHelper

    def initialize(label:)
      super()
      @label = label
    end

    def call
      tag.div(class: look(:stack, gap: :tight)) do
        tag.div(@label, class: look(:sidebar, :section_label)) + content
      end
    end
  end
end
