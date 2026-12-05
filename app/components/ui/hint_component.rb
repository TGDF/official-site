# frozen_string_literal: true

module Ui
  # Help text under a form control; the Field around it sets the gap.
  class HintComponent < ViewComponent::Base
    BASE = "text-caption text-muted-foreground"

    def call
      tag.p(content, class: BASE)
    end
  end
end
