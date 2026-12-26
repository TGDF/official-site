# frozen_string_literal: true

module Ui
  # Actions or links from a button: the ui-sdk Menu, which opens its panel in the top layer and
  # moves through its items with the arrow keys, typeahead and Escape. The trigger is a ghost
  # Button showing who or what the menu is about, the panel a floating surface, each entry a MenuItem. A header labels the items, such as
  # the signed-in account, and a rule sets the footer items apart from those above them; the
  # registry's `menu` places the three. `width:` says whether the trigger is as wide as its content
  # (auto) or fills the frame it sits in (full). The panel keeps the page's own colours when the trigger
  # sits on a strip or the admin's bar.
  class MenuComponent < ViewComponent::Base
    include LooksHelper

    # Which edge of the trigger the panel lines up with.
    ALIGNS = {
      start: "start",
      end: "end"
    }.freeze

    # What the trigger shows: an avatar (the `src:` an Avatar takes),
    # the label given as content, and a caret saying the button opens a menu.
    class TriggerComponent < ViewComponent::Base
      def initialize(avatar: nil)
        super()
        @avatar = avatar
      end

      def call
        safe_join([ avatar,
                    (render(Ui::TextComponent.new(tone: :inherit, size: :md, weight: :strong, class: "block min-w-0 truncate")) { content } if content?),
                    render(Ui::IconComponent.new(name: "chevron-down", tone: :muted, class: ("ml-auto shrink-0" if content?))) ].compact)
      end

      private

      def avatar = (render(Ui::AvatarComponent.new(src: @avatar)) if @avatar)
    end

    renders_one :trigger, TriggerComponent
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
  end
end
