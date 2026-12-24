# frozen_string_literal: true

module Ui
  # A form field: the ui-sdk Field around its label, the control as content, an optional hint and
  # the server's error messages, one gap apart. The Field ties the label, hint and errors to the
  # control; errors set its `invalid`, which marks the control aria-invalid. A horizontal field puts
  # the control before its label on one line, as a checkbox reads.
  class FieldComponent < ViewComponent::Base
    include LooksHelper

    # Whether the control sits beside its label, by orientation.
    ORIENTATIONS = { vertical: false, horizontal: true }.freeze

    # The label is a rendered native <label> (the form builder's `label`), which the Field binds as its own.
    def initialize(label: nil, hint: nil, errors: [], orientation: :vertical)
      super()
      @label = label
      @hint = hint
      @errors = errors
      @row = ORIENTATIONS.fetch(orientation)
    end

    def call
      tag.ui_field(invalid: @errors.any? || nil, class: look(:stack, gap: 2, class: "min-w-0")) do
        safe_join([ control_and_label, hint, *errors ].compact)
      end
    end

    private

    def control_and_label
      label = (tag.ui_field_label(@label, "as-child": true) if @label)
      return safe_join([ label, content ].compact) unless @row

      tag.div(safe_join([ content, label ].compact), class: look(:row, gap: 2, align: :center))
    end

    def hint
      return unless @hint

      tag.ui_field_description(render(Ui::TextComponent.new(size: :sm, tag: :p)) { @hint }, "as-child": true)
    end

    def errors
      @errors.map do |message|
        tag.ui_field_error(render(Ui::TextComponent.new(tone: :destructive, size: :sm, tag: :p)) { message },
                           match: "true", "as-child": true)
      end
    end
  end
end
