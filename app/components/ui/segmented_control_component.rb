# frozen_string_literal: true

module Ui
  # A row of options of which one is checked, for a setting that changes the view. The options are
  # native radios, so the browser moves between them with the arrow keys behind a single tab stop.
  class SegmentedControlComponent < ViewComponent::Base
    ITEM = "inline-flex cursor-pointer items-center justify-center rounded-sm px-3 py-1 text-sm font-medium whitespace-nowrap text-muted-foreground " \
           "hover:text-foreground has-checked:bg-background has-checked:text-foreground has-checked:shadow-sm " \
           "has-focus-visible:ring-2 has-focus-visible:ring-ring".freeze

    renders_many :items, lambda { |value:, checked: false, &block|
      tag.label(class: ITEM) do
        safe_join([ radio_button_tag(@name, value, checked, id: nil, class: "sr-only"), capture(&block) ])
      end
    }

    def initialize(label:, name:, **html)
      super()
      @label = label
      @name = name
      @html = html
    end

    def call
      tag.div(**@html, role: "radiogroup", aria: { label: @label },
                       class: class_names("inline-flex h-9 items-center gap-1 rounded-md bg-muted p-1", @html[:class])) do
        safe_join(items)
      end
    end
  end
end
