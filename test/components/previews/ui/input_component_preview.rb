# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A text-like control for one attribute of an admin form.
  #
  # - Level: Atom
  # - Kind: Form controls
  # - Used in: app/form_builders/ui/form_builder.rb (`f.text_field` and the other input helpers), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 17 more
  # @display max_width 400px
  class InputComponentPreview < ViewComponent::Preview
    # An empty control showing its placeholder; an invalid one has a destructive border, as after a
    # rejected save. Email, number and URL draw the same box as text: only the keyboard and the
    # browser's check differ, so the choices are the ones that look different.
    # @param as select [text_field, date_field, time_field]
    # @param placeholder text
    # @param invalid toggle
    # @param width select {{ DesignSystem.registry.values(:input, :width) }}
    def default(as: :text_field, placeholder: "例如：第一會議室", invalid: false, width: :full)
      render(Ui::InputComponent.new(object_name: :room, method: :name, as: as.to_sym, width: width.to_sym, placeholder:,
                                     aria: { invalid: invalid.presence }))
    end

    # A control holding the record's current value, as an edit form shows it.
    def with_value
      render(Ui::InputComponent.new(object_name: :room, method: :name, object: Room.new(name: "第一會議室")))
    end
  end
end
