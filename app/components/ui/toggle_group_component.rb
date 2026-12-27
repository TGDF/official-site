# frozen_string_literal: true

module Ui
  # Options of one kind under their label, of which any number may be pressed: the ui-sdk Toggle Group,
  # one tab stop whose `value` lists the pressed ones and which reports a change as `valuechange`. It changes
  # what a page shows; options saved with a form are checkboxes, and one option of a few is a SegmentedControl.
  class ToggleGroupComponent < ViewComponent::Base
    include LooksHelper

    renders_many :toggles, ToggleComponent

    def initialize(label:, **html)
      super()
      @label = label
      @html = html
    end

    def call
      tag.div(class: look(:stack, gap: 2)) do
        render(TextComponent.new(size: :sm, weight: :strong, tag: :p, aria: { hidden: true })) { @label } +
          tag.ui_toggle_group(safe_join(toggles), multiple: true, **@html, aria: { label: @label }, class: look(:row, gap: 2, wrap: true))
      end
    end
  end
end
