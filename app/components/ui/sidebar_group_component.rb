# frozen_string_literal: true

module Ui
  # A sidebar entry that expands to its items; it starts open when one of them is current.
  class SidebarGroupComponent < ViewComponent::Base
    # An item is current when the request is on or under its path (Admin::SidebarHelper).
    renders_many :items, lambda { |href:, icon:|
      Ui::SidebarItemComponent.new(href:, icon:, current: helpers.current_admin_path_under?(href))
    }

    def initialize(id:, label:, icon:)
      super()
      @id = id
      @label = label
      @icon = icon
    end

    private

    def open?
      items.any?(&:current?)
    end
  end
end
