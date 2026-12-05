# frozen_string_literal: true

module Ui
  # One option of a segmented control: the ui-sdk Segmented Control item, which is the radio itself.
  # The checked option is drawn from data-checked, which ui-sdk keeps on the checked item; `checked:`
  # writes it on the server so the page shows the choice before the script upgrades the control.
  class SegmentComponent < ViewComponent::Base
    BASE = "inline-flex cursor-pointer items-center justify-center whitespace-nowrap rounded-control px-3 py-1 " \
           "text-label text-muted-foreground hover:text-foreground " \
           "data-checked:bg-background data-checked:text-foreground data-checked:shadow-raised #{States::FOCUS}".freeze

    def initialize(value:, checked: false, **html)
      super()
      @value = value
      @checked = checked
      @html = html
    end

    def call
      tag.ui_segmented_control_item(content, **@html, value: @value, class: class_names(BASE, @html[:class]),
                                                       data: { checked: @checked || nil, **@html.fetch(:data, {}) })
    end
  end
end
