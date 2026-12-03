# frozen_string_literal: true

module Ui
  # Help text under a form control.
  class HintComponent < ViewComponent::Base
    def call
      tag.p(content, class: "mt-1 text-sm text-muted-foreground")
    end
  end
end
