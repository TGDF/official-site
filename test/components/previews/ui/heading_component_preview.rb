# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A heading at a type role; the caller places it, names its level in the page outline and
  # chooses the role. A visually hidden heading gives a page with no visible title its place in the
  # outline.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/ui/section_component.rb` (`display`), `app/components/ui/page_header_component.rb`
  #   (`headline`), `app/components/news_article_component.html.erb`, `app/components/game_component.html.erb`, and 9 more
  class HeadingComponentPreview < ViewComponent::Preview
    # The headings each site draws, by what they name. A role is a size; the level is the page's outline.
    USES = {
      admin: {
        page: { level: 1, role: :headline }, dialog: { level: 2, role: :title },
        compact_slot: { level: 3, role: :slot_title, tone: :primary, flow: :truncate }
      },
      front: {
        home_section: { level: 2, role: :display }, news_title: { level: 1, role: :headline, tone: :primary },
        agenda_day: { level: 2, role: :title, align: :center }, person: { level: 1, role: :title },
        game: { level: 2, role: :game_title, tone: :primary, flow: :wrap }, partner: { level: 3, role: :subtitle },
        speaker: { level: 2, role: :subtitle, tone: :primary }, news_teaser: { level: 2, role: :teaser_title, tone: :primary },
        agenda_slot: { level: 3, role: :slot_title, tone: :primary, flow: :normal },
        partner_level: { level: 2, role: :none, tone: :inherit, align: :inherit },
        hidden_page_title: { level: 1, role: :headline, visibility: :visually_hidden }, plan: { level: 3, role: :headline, visibility: :visible }
      }
    }.freeze

    # Each heading the admin draws, by what it names.
    # @display theme admin
    # @param use select {{ Ui::HeadingComponentPreview::USES[:admin].keys }}
    # @param title text
    def default(use: :page, title: "台北遊戲開發者論壇")
      render(Ui::HeadingComponent.new(**USES[:admin].fetch(use.to_sym))) { title }
    end

    # Each heading the front draws, by what it names. A partner level takes its strip's size, and a page with
    # no visible title still has a hidden one for its outline.
    # @display theme front
    # @param use select {{ Ui::HeadingComponentPreview::USES[:front].keys }}
    # @param title text
    def front(use: :news_title, title: "Taipei Game Developers Forum")
      render(Ui::HeadingComponent.new(**USES[:front].fetch(use.to_sym))) { title }
    end
  end
end
