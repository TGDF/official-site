# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # Lists a record's validation errors at the top of its admin form, as a destructive alert that
  # stays until they are fixed; a valid record renders nothing.
  #
  # - Level: Molecule
  # - Kind: Status
  # - Used in: app/form_builders/ui/form_builder.rb (`f.errors`), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin/speakers/_form.html.erb and 17 more
  # @display theme admin
  class FormErrorsComponentPreview < ViewComponent::Preview
    # A record with one error.
    def default
      room = Room.new
      room.errors.add(:name, :blank)
      in_card(room)
    end

    # A record with several errors, counted in the header.
    def several_errors
      room = Room.new
      room.errors.add(:name, :blank)
      room.errors.add(:order, :not_a_number)
      in_card(room)
    end

    private

    def in_card(record)
      render_with_template(template: "ui/form_component_preview/in_card", locals: { component: Ui::FormErrorsComponent.new(record) })
    end
  end
end
