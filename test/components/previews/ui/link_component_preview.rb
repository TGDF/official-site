# frozen_string_literal: true

module Ui
  # A text link in the primary colour; the variant says how it shows itself as a link.
  #
  # - Level: Element
  # - Kind: Text
  # - Used in: admin table rows (`underline`: news, agendas, sites, menu items, indie space and
  #   night market games), `app/components/partner_item_component.html.erb` (`emphasis`) and the code of
  #   conduct pages (`inline`)
  class LinkComponentPreview < ViewComponent::Preview
    # A record's name in an admin table row, underlined on hover.
    # @display theme admin
    def default
      render(Ui::LinkComponent.new(href: "#")) { "2026 年度開發者大會" }
    end

    # The front's links: a partner's name that changes colour on hover, or a link inside a sentence.
    # @display theme front
    # @param variant select {{ Ui::LinkComponent::VARIANTS.keys - [:underline] }}
    def front(variant: :inline)
      render_with_template(locals: { variant: variant.to_sym })
    end
  end
end
