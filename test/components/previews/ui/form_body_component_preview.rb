# frozen_string_literal: true

module Ui
  # The fields of an admin form, one rhythm apart; the site options set them in columns.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/form_builders/ui/form_builder.rb (`f.body`), app/views/admin/rooms/_form.html.erb, app/views/admin/options/_form.html.erb, app/views/admin_users/sessions/new.html.erb and 18 more
  # @display theme admin
  class FormBodyComponentPreview < ViewComponent::Preview
    # Ticket prices, in one column or in the columns the options form uses.
    # @param columns select {{ Ui::FormBodyComponent::COLUMNS.keys }}
    def default(columns: 1)
      render_with_template(locals: { columns: columns.to_i })
    end
  end
end
