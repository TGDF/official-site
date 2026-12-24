# frozen_string_literal: true

module Templates
  # A page editing one view, such as the agenda: the title as the page's h1, then a surface holding
  # the toolbar acting on the view and the editing organism, given as content. Given an empty state,
  # the page shows it in place of the surface, so a page passes one only when there is nothing to edit.
  class EditorComponent < ViewComponent::Base
    include LooksHelper

    renders_one :toolbar, Ui::ToolbarComponent
    renders_one :empty_state, Ui::EmptyStateComponent

    def initialize(title:, description: nil)
      super()
      @title = title
      @description = description
    end
  end
end
