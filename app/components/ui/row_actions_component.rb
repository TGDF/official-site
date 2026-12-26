# frozen_string_literal: true

module Ui
  # The ghost buttons acting on one table row. The frame owns the gap between them and pulls them
  # out by their own padding, so the first icon lines up with the column's header text; the labels
  # never wrap, and a narrow table scrolls instead. Below md, where a row is a block, the buttons wrap.
  class RowActionsComponent < ViewComponent::Base
    include LooksHelper

    def call
      tag.div(content, class: look(:row_actions))
    end
  end
end
