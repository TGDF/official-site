# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A run of text in a tone other than the page's own, such as a muted caption.
  #
  # - Level: Element
  # - Kind: Text
  # - Used in: `app/components/agenda_component.html.erb`, `app/components/agenda_session_component.html.erb`, `app/components/footer_component.rb`, `app/components/speaker_list_item_component.html.erb`, and 7 more
  class TextComponentPreview < ViewComponent::Preview
    # A muted caption, the component's default.
    # @param tone select {{ Ui::TextComponent::TONES.keys }}
    # @param size select {{ Ui::TextComponent::SIZES.keys }}
    # @param weight select {{ Ui::TextComponent::WEIGHTS.keys }}
    # @param text text
    def default(tone: :muted, size: :base, weight: :normal, text: "Sr. Game Engineer")
      render(Ui::TextComponent.new(tone: tone.to_sym, size: size.to_sym, weight: weight.to_sym)) { text }
    end

    # The site name at the top of the admin sidebar, in the page's own tone.
    # @display theme admin
    def admin_site_name
      render(Ui::TextComponent.new(tone: :default, size: :lg, weight: :semibold, class: "block truncate")) { "2026 台北遊戲開發者論壇" }
    end

    # The hint under the admin sign-in title.
    # @display theme admin
    def admin_hint
      render(Ui::TextComponent.new(size: :sm, tag: :p)) { "輸入信箱及密碼進入管理後台" }
    end
  end
end
