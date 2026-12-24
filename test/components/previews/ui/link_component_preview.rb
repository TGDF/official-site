# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A text link in the primary colour, darker under the pointer; `underline` says when it is underlined.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: table rows and card labels (`hover`), sentences (`always`), names, titles and pictures (`none`)
  class LinkComponentPreview < ViewComponent::Preview
    # A link underlined under the pointer, always, or never.
    # @param underline select {{ DesignSystem.registry.values(:link, :underline) }}
    # @param text text
    def default(underline: :hover, text: "團隊網站")
      render(Ui::LinkComponent.new(href: "#", underline: underline.to_sym)) { text }
    end

    # One link in two places: the primary colour on the page, the strip's foreground on the brand strip.
    # A link never picks a colour; it takes the one its place gives.
    def on_strip
      render_with_template
    end
  end
end
