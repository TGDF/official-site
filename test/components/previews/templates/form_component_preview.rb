# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme admin
  # An admin page holding one form: the title as its h1, the locale switch above the card and the form
  # on it.
  #
  # - Level: Template
  # - Used in: every admin new and edit page, and app/views/admin/options
  class FormComponentPreview < ViewComponent::Preview
    # An admin edit page of a translated record, with its locale switch.
    def default
      render_with_template
    end
  end
end
