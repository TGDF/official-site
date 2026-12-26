# frozen_string_literal: true

module Ui
  # The heading of a group of rows in a table, such as the sessions of one day, with how many it holds. It
  # spans the table's `columns:`, and its rows follow it.
  class TableGroupComponent < ViewComponent::Base
    include LooksHelper

    def initialize(columns:, count: nil)
      super()
      @columns = columns
      @count = count
    end

    def call
      tag.tr(class: look(:table_group)) do
        tag.th(safe_join([ content, count ].compact, " "), colspan: @columns, scope: "colgroup", class: look(:table_group, :cell))
      end
    end

    private

    def count = (render(Ui::TextComponent.new(size: :sm, weight: :regular, class: look(:table_group, :count))) { @count } if @count)
  end
end
