# frozen_string_literal: true

module Ui
  # A row of options of which one is checked, for a setting that changes the view: the ui-sdk
  # Segmented Control on the registry's `segment` track, each option a Segment. `tone: :primary` fills the
  # checked option with the year's dark colour, for a choice visitors make on the front. The fill is the ui-sdk
  # indicator, which slides to the option picked; until it is placed, the checked option draws its own.
  # It moves between options with the arrow keys behind a single tab stop, reports a change as `valuechange` with the new `value`,
  # and submits under `name` through ElementInternals. The server writes only where the value starts,
  # so a morph of a refreshed page never marks a second option checked beside the one picked since.
  class SegmentedControlComponent < ViewComponent::Base
    include LooksHelper

    renders_many :items, lambda { |value:, checked: false|
      @value = value if checked
      Ui::SegmentComponent.new(value:, tone: @tone)
    }

    def initialize(label:, name:, tone: :default, **html)
      super()
      @label = label
      @name = name
      @tone = tone
      @html = html
    end

    def call
      segments = items # sets the checked value
      tag.ui_segmented_control(safe_join([ indicator, *segments ]), **@html, name: @name, "default-value": @value, aria: { label: @label },
                                                    class: look(:segment, tone: @tone, class: @html[:class]))
    end

    private

    def indicator = tag.ui_segmented_control_indicator(class: look(:segment, :indicator, tone: @tone))
  end
end
