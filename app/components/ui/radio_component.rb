# frozen_string_literal: true

module Ui
  # One of a few options of which one is chosen and then saved with its form: the ui-sdk Radio, for a Radio
  # Group to wrap, which holds the value, its name and the arrow keys (the form builder's
  # `collection_radio_buttons`). A choice that takes effect at once is a Segmented Control. `checked:` is written
  # on the server too, so the radio shows its state before the script upgrades it. It is round where a checkbox
  # is square, so the shape says one or many.
  class RadioComponent < ViewComponent::Base
    include LooksHelper

    def initialize(value:, checked: false, **html)
      super()
      @value = value
      @checked = checked
      @html = html
    end

    def call
      data = { checked: @checked || nil }
      tag.ui_radio(tag.ui_radio_indicator(class: look(:radio, :indicator), data:), **@html, value: @value, data: { **data, **@html.fetch(:data, {}) },
                                                                                    class: look(:radio, class: @html[:class]))
    end
  end
end
