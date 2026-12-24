# frozen_string_literal: true

# The named variants of each image. An image's box on the page comes from its variant, so every
# size an image is shown at has a name here (docs/design-system.md#size).
module ImageVariants
  AVATAR = {
    v1: { resize_to_fill: [ 270, 270 ] },
    v1_large: { resize_to_fill: [ 370, 370 ] }
  }.freeze

  GAME_THUMBNAIL = {
    thumb: { resize_to_fill: [ 640, 360 ] },
    large: { resize_to_fill: [ 1920, 1080 ] }
  }.freeze

  SLIDER = {
    large: { resize_to_fill: [ 1920, 850 ] },
    thumb: { resize_to_fill: [ 384, 170 ] },
    # A slider's row in the admin's table.
    preview: { resize_to_fill: [ 144, 64 ] }
  }.freeze

  NEWS_THUMBNAIL = {
    thumb: { resize_to_fill: [ 570, 355 ] },
    large: { resize_to_fill: [ 1920, 420 ] },
    medium: { resize_to_fill: [ 770, 420 ] },
    small_square: { resize_to_fill: [ 80, 80 ] }
  }.freeze

  LOGO = {
    v1: { resize_to_fill: [ 270, 120 ] },
    # A partner's logo among the others on the home page.
    small: { resize_to_fill: [ 160, 71 ] }
  }.freeze

  # The front header keeps its logo this tall (--spacing-site-logo-height), so change both together.
  SITE_LOGO = {
    default: { resize_to_fit: [ 400, 64 ] }
  }.freeze

  SITE_FIGURE = {
    default: { resize_to_fill: [ 1920, 1080 ] }
  }.freeze
end
