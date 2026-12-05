# frozen_string_literal: true

module Ui
  # @display theme admin
  # A table row for one record; a disabled row, such as a deactivated administrator, is drawn in muted text.
  #
  # - Level: Atom
  # - Kind: Tables
  # - Used in: app/components/ui/table_component.html.erb, app/views/admin/days/_day.html.erb, app/views/admin/tags/_tag.html.erb, app/views/admin/sessions/_session.html.erb and 13 more
  class TableRowComponentPreview < ViewComponent::Preview
    # An administrator's row, dimmed once the account is deactivated.
    # @param disabled toggle
    def default(disabled: false)
      render_with_template(locals: { disabled: })
    end

    # A disabled row in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/table_row_component_preview/default", locals: { disabled: true })
    end
  end
end
