# frozen_string_literal: true

module Ui
  # The states every control and item draws the same way (docs/design-system.md#states).
  module States
    FOCUS = "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
    DISABLED = "disabled:pointer-events-none disabled:opacity-50"
    INVALID = "aria-invalid:border-destructive aria-invalid:focus-visible:ring-destructive"
    CURRENT = "aria-current:bg-selected aria-current:text-selected-foreground"
  end
end
