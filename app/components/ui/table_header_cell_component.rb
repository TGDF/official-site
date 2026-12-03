# frozen_string_literal: true

module Ui
  class TableHeaderCellComponent < ViewComponent::Base
    def call
      tag.th(content, class: "px-4 py-3 text-left text-sm font-medium text-muted-foreground")
    end
  end
end
