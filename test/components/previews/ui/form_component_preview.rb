# frozen_string_literal: true

module Ui
  # @logical_path organisms
  # The form of one record, as an admin page or dialog places it: errors, the body of fields or its
  # panels, and the actions, filled through Ui::FormBuilder.
  #
  # - Level: Organism
  # - Kind: Forms
  # - Used in: app/form_builders/ui/form_builder.rb (`f.body`, `f.panels`, `f.actions`), app/views/admin/*/_form.html.erb, app/views/admin_users/sessions/new.html.erb
  class FormComponentPreview < ViewComponent::Preview
    # A rejected form: errors above its fields, a hint, a checkbox field and the actions.
    def default
      menu_item = MenuItem.new
      menu_item.errors.add(:name, :blank)
      render_with_template(locals: { menu_item: })
    end

    # A page's form: what the record is about on the main panel, what is set once beside it, and the
    # actions on their own bar.
    def panels
      render_with_template
    end

    # Ticket prices, in one column or in the columns the site options set them in.
    # @param columns select {{ Ui::FormComponent::BodyComponent::COLUMNS.keys }}
    def columns(columns: 1)
      render_with_template(locals: { columns: columns.to_i })
    end
  end
end
