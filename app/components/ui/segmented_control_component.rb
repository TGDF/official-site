# frozen_string_literal: true

module Ui
  # A row of options of which one is checked, for a setting that changes the view: the ui-sdk
  # Segmented Control on a muted track, each option a Segment. It moves between options with the
  # arrow keys behind a single tab stop, reports a change as `valuechange` with the new `value`,
  # and submits under `name` through ElementInternals. The server writes only where the value starts,
  # so a morph of a refreshed page never marks a second option checked beside the one picked since.
  class SegmentedControlComponent < ViewComponent::Base
    renders_many :items, lambda { |value:, checked: false|
      @value = value if checked
      Ui::SegmentComponent.new(value:)
    }

    def initialize(label:, name:, **html)
      super()
      @label = label
      @name = name
      @html = html
    end

    def call
      segments = items # sets the checked value
      render Ui::CardComponent.new(**@html, variant: :muted, shape: :surface, tag: "ui-segmented-control", name: @name,
                                            "default-value": @value, aria: { label: @label },
                                            class: class_names("inline-flex h-9 items-center gap-1 p-1", @html[:class])) do
        safe_join(segments)
      end
    end
  end
end
