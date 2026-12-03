# frozen_string_literal: true

module Ui
  # A button that opens a panel of links. The root carries data-open while the panel shows.
  class DropdownMenuComponent < ViewComponent::Base
    # The root wraps the trigger so the panel opens under it wherever the menu is placed.
    ROOTS = {
      start: "relative w-full",
      end: "relative inline-block"
    }.freeze

    PANELS = {
      start: "left-0 mt-1 w-full",
      end: "right-0 mt-2 w-56"
    }.freeze

    renders_one :trigger
    renders_many :items, "Ui::MenuItemComponent"
    renders_many :footer_items, "Ui::MenuItemComponent"
    renders_one :header

    def initialize(label: nil, align: :end, trigger_class: nil)
      super()
      @label = label
      @align = align
      @trigger_class = trigger_class
    end

    private

    def panel_id
      @panel_id ||= "dropdown-#{object_id}"
    end
  end
end
