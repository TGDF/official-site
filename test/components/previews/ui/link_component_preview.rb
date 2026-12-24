# frozen_string_literal: true

require_relative "../preview_images"

module Ui
  # @logical_path atoms
  # A text link in the primary colour; the variant says how it shows itself as a link.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: admin table rows (`underline`: news, agendas, sites, menu items, indie space and
  #   night market games), front game card labels (`underline`), names and titles that change colour on
  #   hover (`emphasis`: partner items, speaker cards, news items, agenda subjects and speakers), and the
  #   code of conduct pages (`inline`)
  class LinkComponentPreview < ViewComponent::Preview
    include PreviewImages

    # A record's name in an admin table row, underlined on hover.
    # @display theme admin
    def default
      render(Ui::LinkComponent.new(href: "#")) { "2026 年度開發者大會" }
    end

    # The front's links: a game card label, a partner's name that changes colour on hover, a link
    # inside a sentence, or a partner's logo.
    # @display theme front
    # @param variant select {{ DesignSystem.registry.values(:link, :variant) }}
    def front(variant: :inline)
      render_with_template(locals: { variant: variant.to_sym, partner: with_image(Sponsor.new, :logo) })
    end

    # One link in two places: the primary colour on the page, the strip's foreground on the brand strip.
    # A link never picks a colour; it takes the one its place gives, and the admin's primary is blue.
    # @display theme front
    def on_strip
      render_with_template
    end
  end
end
