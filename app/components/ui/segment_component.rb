# frozen_string_literal: true

module Ui
  # One option of a segmented control: the ui-sdk Segmented Control item, which is the radio itself.
  # The checked option is drawn from data-checked, which ui-sdk keeps on the checked item; `checked:`
  # writes it on the server so the page shows the choice before the script upgrades the control.
  # Its look is the registry's `segment` item, in its control's `tone`.
  class SegmentComponent < ViewComponent::Base
    include LooksHelper

    def initialize(value:, checked: false, tone: :default, **html)
      super()
      @value = value
      @checked = checked
      @tone = tone
      @html = html
    end

    def call
      tag.ui_segmented_control_item(content, **@html, value: @value, class: look(:segment, :item, tone: @tone, class: @html[:class]),
                                                       data: { checked: @checked || nil, **@html.fetch(:data, {}) })
    end
  end
end
