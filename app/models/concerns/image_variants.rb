# frozen_string_literal: true

# The named variants of each image. An image's box on the page comes from its variant, so every
# size an image is shown at has a name here, on one of four ratios (docs/design-system.md#image).
module ImageVariants
  AVATAR = {
    v1: { resize_to_fill: [ 384, 384 ] },
    # A speaker's row in the admin's table.
    preview: { resize_to_fill: [ 48, 48 ] }
  }.freeze

  GAME_THUMBNAIL = {
    thumb: { resize_to_fill: [ 640, 360 ] }
  }.freeze

  SLIDER = {
    large: { resize_to_fill: [ 1920, 960 ] },
    thumb: { resize_to_fill: [ 384, 192 ] },
    # A slider's row in the admin's table.
    preview: { resize_to_fill: [ 128, 64 ] },
    # The years before 2:1 draw their key visuals at 1920×850, so each size has a crop for them
    # (Site#slider_variant).
    legacy_large: { resize_to_fill: [ 1920, 850 ] },
    legacy_thumb: { resize_to_fill: [ 384, 170 ] },
    legacy_preview: { resize_to_fill: [ 144, 64 ] }
  }.freeze

  NEWS_THUMBNAIL = {
    thumb: { resize_to_fill: [ 640, 360 ] },
    large: { resize_to_fill: [ 1024, 576 ] }
  }.freeze

  # Partners draw their logos for a 9:4 box, so another ratio would cut their names.
  LOGO = {
    v1: { resize_to_fill: [ 288, 128 ] },
    # A partner's logo among the others on the home page.
    small: { resize_to_fill: [ 144, 64 ] }
  }.freeze

  # The front header keeps its logo this tall (--spacing-site-logo-height), so change both together.
  SITE_LOGO = {
    default: { resize_to_fit: [ 400, 64 ] }
  }.freeze

  SITE_FIGURE = {
    default: { resize_to_fill: [ 1920, 1080 ] }
  }.freeze
end
