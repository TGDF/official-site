# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A heading at a type role; the caller places it, names its level in the page outline and
  # chooses the role. A visually hidden heading gives a page with no visible title its place in the
  # outline.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/ui/section_component.rb` (`display`), `app/components/ui/page_header_component.rb`
  #   (`headline`), `app/components/news_article_component.html.erb`, `app/components/game_component.html.erb`, and 9 more
  class HeadingComponentPreview < ViewComponent::Preview
    # A front heading at each role and tone.
    # @param level select [1, 2, 3]
    # @param role select {{ %i[display headline title subtitle teaser_title slot_title game_title none] }}
    # @param tone select {{ %i[inherit primary] }}
    # @param visibility select {{ %i[visible visually_hidden] }}
    # @param title text
    def default(level: 1, role: :headline, tone: :inherit, visibility: :visible, title: "Taipei Game Developers Forum")
      render(Ui::HeadingComponent.new(level: level.to_i, role: role.to_sym, tone: tone.to_sym,
                                       visibility: visibility.to_sym)) { title }
    end

    # The site name above the admin sign-in form, the page's headline.
    # @display theme admin
    def admin_sign_in
      render(Ui::HeadingComponent.new(level: 1, role: :headline)) { "台北遊戲開發者論壇" }
    end
  end
end
