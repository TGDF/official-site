# frozen_string_literal: true

module Ui
  # The submit and cancel buttons at the end of an admin form.
  #
  # - Level: Element
  # - Kind: Frames
  # - Used in: app/form_builders/ui/form_builder.rb (`f.actions`), app/views/admin/rooms/_form.html.erb, app/views/admin/users/_form.html.erb, app/views/admin/speakers/_form.html.erb and 17 more
  # @display theme admin
  class FormActionsComponentPreview < ViewComponent::Preview
    # A submit and a cancel button, right-aligned under a rule.
    def default
      render_with_template
    end
  end
end
