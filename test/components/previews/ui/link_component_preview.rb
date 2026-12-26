# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A text link in the year's dark colour, or the text's own in the admin; `underline` says when it is underlined.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: table rows and card labels (`hover`), sentences (`always`), record names in a list (`quiet`), names, titles and pictures (`none`)
  class LinkComponentPreview < ViewComponent::Preview
    # A link underlined under the pointer, always, quietly, or never.
    # @param underline select {{ DesignSystem.registry.values(:link, :underline) }}
    # @param text text
    def default(underline: :hover, text: "團隊網站")
      render(Ui::LinkComponent.new(href: "#", underline: underline.to_sym)) { text }
    end

    # One link in two places: the link colour on the page, the strip's foreground on the brand strip.
    # A link never picks a colour; it takes the one its place gives.
    def on_strip
      render_with_template
    end
  end
end
