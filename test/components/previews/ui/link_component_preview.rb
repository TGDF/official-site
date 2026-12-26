# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A text link in the year's dark colour, or the text's own in the admin; `underline` says when it is underlined.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: table rows and card labels (`hover`), sentences (`always`), record names in a list (`quiet`), names, titles and pictures (`none`), a record's title (`stretched`)
  class LinkComponentPreview < ViewComponent::Preview
    # A link underlined under the pointer, always, quietly, or never, in the link colour or its title's.
    # @param underline select {{ DesignSystem.registry.values(:link, :underline) }}
    # @param tone select {{ DesignSystem.registry.values(:link, :tone) }}
    # @param stretched toggle
    # @param text text
    def default(underline: :hover, tone: :primary, stretched: false, text: "團隊網站")
      render(Ui::LinkComponent.new(href: "#", underline: underline.to_sym, tone: tone.to_sym, stretched:)) { text }
    end

    # One link in two places: the link colour on the page, the strip's foreground on the brand strip.
    # Its colour is the one its place gives.
    def on_strip
      render_with_template
    end
  end
end
