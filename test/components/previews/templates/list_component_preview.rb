# frozen_string_literal: true

module Templates
  # @logical_path templates
  # @display theme admin
  # An admin index: the page's title as its h1, an action on the whole list beside it, and the
  # records in a table on a card, or an empty state when there are none.
  #
  # - Level: Template
  # - Used in: every admin index page
  class ListComponentPreview < ViewComponent::Preview
    # The passkeys: a page action beside the title and a table of records.
    def default
      render_with_template
    end

    # No passkeys yet: the empty state in place of the table.
    def empty
      render_with_template
    end
  end
end
