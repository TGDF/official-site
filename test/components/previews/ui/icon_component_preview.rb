# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it. A size
  # draws the glyph at the height of its square box (md 16px, lg 20px); `inline` keeps the
  # surrounding font size.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: admin sidebar items and groups (`md`), button icons (`md`), alerts (`lg`, status tones),
  #   the admin sidebar toggle (`lg`), the admin header and site switcher carets (`inline`, `muted`),
  #   game links, news dates and speaker session times (`inline`), and the navigation toggle (`inline`)
  class IconComponentPreview < ViewComponent::Preview
    # An icon by itself, at each size and tone. It sits in an open group, where `on_open` turns it over.
    # @param name text
    # @param size select {{ DesignSystem.registry.values(:icon, :size) }}
    # @param tone select {{ DesignSystem.registry.values(:icon, :tone) }}
    # @param turn select {{ DesignSystem.registry.values(:icon, :turn) }}
    def default(name: "edit", size: :md, tone: :inherit, turn: :none)
      render_with_template(locals: { name:, size: size.to_sym, tone: tone.to_sym, turn: turn.to_sym })
    end

    # An icon at the text's own size, as before a news date.
    def beside_text
      render_with_template
    end
  end
end
