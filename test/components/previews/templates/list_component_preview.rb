# frozen_string_literal: true

module Templates
  # @display theme admin
  # An admin index: the page's title as its h1, an action on the whole list beside it, and the
  # records in a table on a card, or an empty state when there are none.
  #
  # - Level: Template
  # - Used in: app/views/admin/tags/index.html.erb; the other admin indexes are to fill it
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
