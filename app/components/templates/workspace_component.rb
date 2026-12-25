# frozen_string_literal: true

module Templates
  # A page with one work area, such as the agenda's grid: the title as the page's h1, then a surface
  # holding a toolbar and, below it, the work area given as content. Given an empty state, the page
  # shows it in place of the surface, so a page passes one only when there is nothing to work on.
  class WorkspaceComponent < ViewComponent::Base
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
