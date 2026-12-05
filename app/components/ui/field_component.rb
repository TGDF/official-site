# frozen_string_literal: true

module Ui
  # A form field: the ui-sdk Field around its label, the control as content, an optional hint and
  # the server's error messages, one gap apart. The Field ties the label, hint and errors to the
  # control; errors set its `invalid`, which marks the control aria-invalid. A `:check` layout puts
  # the control before its label on one line, as a checkbox reads.
  class FieldComponent < ViewComponent::Base
    BASE = "flex min-w-0 flex-col gap-2"
    # Where the label sits: above the control, or after it on one row.
    LAYOUTS = { stack: nil, check: "flex items-center gap-2" }.freeze

    # The label is the rendered Ui::LabelComponent, a native <label> the Field binds as its own.
    def initialize(label: nil, hint: nil, errors: [], layout: :stack)
      super()
      @label = label
      @hint = hint
      @errors = errors
      @row = LAYOUTS.fetch(layout)
    end

    def call
      tag.ui_field(invalid: @errors.any? || nil, class: BASE) do
        safe_join([ control_and_label, hint, *errors ].compact)
      end
    end

    private

    def control_and_label
      label = (tag.ui_field_label(@label, "as-child": true) if @label)
      return safe_join([ label, content ].compact) unless @row

      tag.div(safe_join([ content, label ].compact), class: @row)
    end

    def hint
      return unless @hint

      tag.ui_field_description(render(Ui::HintComponent.new) { @hint }, "as-child": true)
    end

    def errors
      @errors.map do |message|
        tag.ui_field_error(render(Ui::TextComponent.new(tone: :destructive, role: :caption, tag: :p)) { message },
                           match: "true", "as-child": true)
      end
    end
  end
end
