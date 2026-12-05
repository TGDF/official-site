# frozen_string_literal: true

module Ui
  # The states every control and item draws the same way (docs/design-system.md#states).
  module States
    FOCUS = "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
    DISABLED = "disabled:pointer-events-none disabled:opacity-50"
    INVALID = "aria-invalid:border-destructive aria-invalid:focus-visible:ring-destructive"
    CURRENT = "aria-current:bg-selected aria-current:text-selected-foreground"
    HOVER = "hover:bg-accent hover:text-accent-foreground"
    # An option picked up from the keyboard, or chosen in a list.
    SELECTED = "aria-selected:bg-selected aria-selected:text-selected-foreground"
    # A carried item: its place fades while a copy on a popover surface follows the pointer.
    CARRIED = "data-dragging:border-dashed data-dragging:opacity-50 data-drag-preview:bg-popover data-drag-preview:shadow-lg"
    # An item that follows the pointer itself, as it is reordered or resized, lifts above the others.
    MOVED = "data-dragging:z-10 data-dragging:shadow-lg data-resizing:z-10 data-resizing:shadow-lg"
    # Where a drop would land.
    DROP_TARGET = "data-active:border-primary data-active:bg-accent data-active:text-accent-foreground"
  end
end
