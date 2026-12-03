# frozen_string_literal: true

module Ui
  # The label of a form control: above it, or inline after a checkbox.
  #
  # - Level: Element
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.field`, `f.check_box_field`), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 18 more
  # @display theme admin
  class LabelComponentPreview < ViewComponent::Preview
    # A label with given text, in the chosen placement.
    # @param placement select {{ Ui::LabelComponent::STYLES.keys }}
    # @param text text
    def default(placement: :stacked, text: "Name")
      render(Ui::LabelComponent.new(object_name: :room, method: :name, text:, placement: placement.to_sym))
    end

    # A label without text, named from the attribute's translation.
    def from_attribute
      render(Ui::LabelComponent.new(object_name: :room, method: :name, object: Room.new))
    end
  end
end
