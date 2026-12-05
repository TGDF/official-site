# frozen_string_literal: true

module Ui
  # The states every control and item draws the same way (docs/design-system.md#states).
  module States
    FOCUS = "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
    DISABLED = "disabled:pointer-events-none disabled:opacity-50"
    INVALID = "aria-invalid:border-destructive aria-invalid:focus-visible:ring-destructive"
    CURRENT = "aria-current:bg-selected aria-current:text-selected-foreground"
    HOVER = "hover:bg-accent hover:text-accent-foreground"
    # The item a ui-sdk list or menu has under the pointer or keyboard focus.
    HIGHLIGHTED = "data-highlighted:bg-accent data-highlighted:text-accent-foreground"
    # An option picked up from the keyboard, or chosen in a list.
    SELECTED = "aria-selected:bg-selected aria-selected:text-selected-foreground"
    # A carried item: it can be grabbed, and once dragged its place fades while a copy on a popover
    # surface follows the pointer.
    CARRIED = "cursor-grab touch-none select-none data-dragging:border-dashed data-dragging:opacity-50 " \
              "data-drag-preview:bg-popover data-drag-preview:shadow-floating"
    # An item that follows the pointer itself, as it is reordered or resized, lifts above the others.
    MOVED = "data-dragging:z-raised data-dragging:shadow-floating data-resizing:z-raised data-resizing:shadow-floating"
    # A reordered item: it can be grabbed, and once dragged it follows the pointer along its row
    # while the others make room.
    REORDERED = "cursor-grab touch-none data-dragging:relative data-dragging:translate-x-(--drag-x) data-dragging:cursor-grabbing"
    # A resized item leaves its grid's rows and columns and takes the box the drag gives it.
    RESIZED = "touch-none data-resizing:absolute data-resizing:m-0 data-resizing:top-(--resize-y) data-resizing:left-(--resize-x) " \
              "data-resizing:h-(--resize-height) data-resizing:w-(--resize-width) data-resizing:cursor-grabbing"
    # Where a drop would land.
    DROP_TARGET = "data-active:border-primary data-active:bg-accent data-active:text-accent-foreground"
    # A place with nothing in it yet: an open frame, set apart from the filled surfaces around it.
    EMPTY = "data-empty:border-dashed data-empty:border-input data-empty:bg-card"
  end
end
