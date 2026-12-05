# frozen_string_literal: true

module Ui
  # Actions or links from a button: the ui-sdk Menu, which opens its panel in the top layer and
  # moves through its items with the arrow keys, typeahead and Escape. The trigger is a ghost
  # Button, the panel a floating Card, each entry a MenuItem. A header labels the items, such as
  # the signed-in account, and a rule sets the footer items apart from those above them.
  class MenuComponent < ViewComponent::Base
    # Which edge of the trigger the panel lines up with.
    ALIGNS = {
      start: "start",
      end: "end"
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

    def trigger_class
      class_names("w-full" => @width == :full)
    end
  end
end
