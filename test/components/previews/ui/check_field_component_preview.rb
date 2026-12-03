# frozen_string_literal: true

module Ui
  # A checkbox and its label on one line, one gap apart.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/form_builders/ui/form_builder.rb (`f.check_box_field`, the remove control of `f.image_field`), app/views/admin/agenda_times/_form.html.erb, app/views/admin/menu_items/_form.html.erb, app/views/admin/users/_form.html.erb and 6 more
  # @display theme admin
  class CheckFieldComponentPreview < ViewComponent::Preview
    # A checkbox and its label, unchecked or checked.
    # @param checked toggle
    def default(checked: false)
      render_with_template(locals: { agenda_time: AgendaTime.new(single: checked) })
    end
  end
end
