# frozen_string_literal: true

module Ui
  # A Font Awesome 4 icon, hidden from assistive technology; the text beside it names it. A size
  # draws the glyph at the height of its square box (sm 14px, md 16px, lg 20px); `none` keeps the
  # surrounding font size.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: admin sidebar items and groups (`md`), button icons (`md`), alerts (`lg`, status tones),
  #   the admin sidebar toggle (`lg`), the admin header and site switcher carets (`none`, `muted`),
  #   front game links, news dates and speaker session times (`none`), and the navigation toggle (`none`)
  class IconComponentPreview < ViewComponent::Preview
    # An admin icon beside a label, at each size and tone.
    # @display theme admin
    # @param name text
    # @param size select {{ Ui::IconComponent::SIZES.keys }}
    # @param tone select {{ Ui::IconComponent::TONES.keys }}
    def default(name: "edit", size: :md, tone: :inherit)
      render_with_template(locals: { name:, size: size.to_sym, tone: tone.to_sym })
    end

    # A front icon at the text's own size, as before a news date.
    # @display theme front
    def front
      render_with_template
    end
  end
end
