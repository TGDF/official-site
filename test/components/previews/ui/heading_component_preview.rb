# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A heading at a type role; the caller places it and names its level in the page outline.
  # Without a role, an h1 is the page's headline and any other level a section's or card's title.
  # A visually hidden heading gives a page with no visible title its place in the outline.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/ui/section_component.rb` (`display`), `app/components/ui/page_header_component.rb`
  #   (`headline`), `app/components/news_article_component.html.erb`, `app/components/game_component.html.erb`, and 9 more
  class HeadingComponentPreview < ViewComponent::Preview
    # A front heading at each role and tone.
    # @param level select [1, 2, 3]
    # @param role select {{ Ui::HeadingComponent::ROLES.keys }}
    # @param tone select {{ Ui::HeadingComponent::TONES.keys }}
    # @param visibility select {{ Ui::HeadingComponent::VISIBILITIES.keys }}
    # @param title text
    def default(level: 1, role: :headline, tone: :default, visibility: :visible, title: "Taipei Game Developers Forum")
      render(Ui::HeadingComponent.new(level: level.to_i, role: role.to_sym, tone: tone.to_sym,
                                       visibility: visibility.to_sym)) { title }
    end

    # The site name above the admin sign-in form, the page's headline.
    # @display theme admin
    def admin_sign_in
      render(Ui::HeadingComponent.new(level: 1)) { "台北遊戲開發者論壇" }
    end
  end
end
