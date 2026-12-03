# frozen_string_literal: true

module Ui
  # A button that opens a panel of links. The root carries data-open while the panel shows.
  class DropdownMenuComponent < ViewComponent::Base
    ROOT = "group/dropdown relative"
    TRIGGER = "flex w-full cursor-pointer items-center gap-2 rounded-md #{States::FOCUS}".freeze
    # The panel is at least as wide as the sidebar's content and grows with its items.
    PANEL = "absolute top-full z-50 mt-2 hidden min-w-56 rounded-lg border border-border bg-popover py-1 shadow-lg group-data-open/dropdown:block"

    # Which edge of the trigger the panel lines up with.
    ALIGNS = {
      start: "left-0",
      end: "right-0"
    }.freeze

    # Whether the trigger is as wide as its content or fills the frame it sits in.
    WIDTHS = {
      fit: "inline-block",
      full: "block w-full"
    }.freeze

    renders_one :trigger
    renders_many :items, "Ui::MenuItemComponent"
    renders_many :footer_items, "Ui::MenuItemComponent"
    renders_one :header

    def initialize(label: nil, align: :end, width: :full, open: false)
      super()
      @label = label
      @align = align
      @width = width
      @open = open
    end

    private

    def root_class
      "#{ROOT} #{WIDTHS.fetch(@width)}"
    end

    def panel_class
      "#{PANEL} #{ALIGNS.fetch(@align)}"
    end

    def panel_id
      @panel_id ||= "dropdown-#{object_id}"
    end
  end
end
