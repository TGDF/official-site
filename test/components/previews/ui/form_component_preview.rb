# frozen_string_literal: true

module Ui
  # Fields, errors and actions as Ui::FormBuilder renders them.
  # @display theme admin
  class FormComponentPreview < ViewComponent::Preview
    def default
      room = Room.new
      room.errors.add(:name, :blank)
      render_with_template(locals: { room: })
    end

    def image_field
      render_with_template(locals: { speaker: Speaker.new })
    end
  end
end
