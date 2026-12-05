# frozen_string_literal: true

module Ui
  # A row of options of which one is checked, for a setting that changes the view: the ui-sdk
  # Segmented Control on the registry's muted `segment` track, each option a Segment. It moves between options with the
  # arrow keys behind a single tab stop, reports a change as `valuechange` with the new `value`,
  # and submits under `name` through ElementInternals. The server writes only where the value starts,
  # so a morph of a refreshed page never marks a second option checked beside the one picked since.
  class SegmentedControlComponent < ViewComponent::Base
    include LooksHelper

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
      tag.ui_segmented_control(safe_join(segments), **@html, name: @name, "default-value": @value, aria: { label: @label },
                                                    class: look(:segment, class: @html[:class]))
    end
  end
end
