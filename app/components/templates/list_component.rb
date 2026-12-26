# frozen_string_literal: true

module Templates
  # An index page: the page's title as its h1, how many records it holds and
  # the actions on the whole list beside it, and the records in a Table on a surface. Given an empty state, the page shows it in place of the table,
  # so a page passes one only when it has no records.
  class ListComponent < ViewComponent::Base
    include LooksHelper

    renders_one :header, Ui::PageHeaderComponent
    renders_one :table, Ui::TableComponent
    renders_one :empty_state, Ui::EmptyStateComponent

    delegate :with_action, to: :header

    def initialize(title:, description: nil, count: nil)
      super()
      with_header(title:, description:, count:)
    end
  end
end
