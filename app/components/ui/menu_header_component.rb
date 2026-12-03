# frozen_string_literal: true

module Ui
  # Text that labels a menu, such as the signed-in account.
  class MenuHeaderComponent < ViewComponent::Base
    def call
      tag.p(content, class: "truncate px-3 py-2 text-sm text-muted-foreground")
    end
  end
end
