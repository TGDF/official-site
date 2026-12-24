# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A heading, sized by what it names: a page (`lg`), a part of the page (`md`) or one record
  # (`sm`). A visually hidden heading gives a page with no visible title its place in the
  # outline.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/ui/section_component.rb` (`md`), `app/components/ui/page_header_component.rb`
  #   (`lg`), `app/components/news_article_component.html.erb`, `app/components/game_component.html.erb`, and 9 more
  class HeadingComponentPreview < ViewComponent::Preview
    # The headings the site draws, by what they name: one for each look. The level is the page's outline.
    USES = {
      page: { level: 1, size: :lg }, article: { level: 1, size: :lg, tone: :primary },
      section: { level: 2, size: :md }, day: { level: 2, size: :md, align: :center }, record: { level: 3, size: :sm },
      linked_record: { level: 2, size: :sm, tone: :primary, flow: :wrap },
      short_slot: { level: 3, size: :sm, tone: :primary, flow: :truncate },
      on_a_strip: { level: 2, size: :inherit, tone: :inherit, align: :inherit, flow: :normal, visibility: :visible },
      hidden_page: { level: 1, size: :lg, visibility: :visually_hidden }
    }.freeze

    # Each heading, by what it names. On a strip it takes the strip's size and colour; a page with no visible
    # title still has a hidden one for its outline, so nothing shows for it here.
    # @param use select {{ Ui::HeadingComponentPreview::USES.keys }}
    # @param title text
    def default(use: :page, title: "台北遊戲開發者論壇 TGDF")
      render(Ui::HeadingComponent.new(**USES.fetch(use.to_sym))) { title }
    end
  end
end
