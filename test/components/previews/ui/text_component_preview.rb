# frozen_string_literal: true

module Ui
  # @display theme front
  #
  # A run of text at a type role and a tone other than the page's own, such as a muted caption, a
  # form field's label or its hint. Without a role it takes its container's.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: `app/components/agenda/slot_component.html.erb`, `app/components/agenda/editor_component.html.erb`,
  #   `app/components/footer_component.rb`, `app/components/speaker_item_component.html.erb`, and 7 more
  class TextComponentPreview < ViewComponent::Preview
    # A muted caption, as a session's time on the agenda.
    # @param tone select {{ %i[muted subtle inherit primary destructive] }}
    # @param role select {{ %i[none body label caption subtitle] }}
    # @param weight select {{ %i[normal emphasis strong] }}
    # @param text text
    def default(tone: :muted, role: :caption, weight: :normal, text: "10:00 - 10:40")
      render(Ui::TextComponent.new(tone: tone.to_sym, role: role.to_sym, weight: weight.to_sym)) { text }
    end

    # The site name at the top of the admin sidebar, in the page's own tone.
    # @display theme admin
    def admin_site_name
      render(Ui::TextComponent.new(tone: :inherit, role: :label, weight: :strong, flow: :truncate, class: "block")) { "2026 台北遊戲開發者論壇" }
    end

    # The hint under the admin sign-in title.
    # @display theme admin
    def admin_hint
      render(Ui::TextComponent.new(role: :body, tag: :p)) { "輸入信箱及密碼進入管理後台" }
    end

    # A form field's label: text at the label role, in the page's own colour.
    # @display theme admin
    def field_label
      render(Ui::TextComponent.new(tag: :label, role: :label, tone: :inherit)) { "場地名稱" }
    end

    # A form field's hint under its control.
    # @display theme admin
    def field_hint
      render(Ui::TextComponent.new(tag: :p, role: :caption)) { "留空則保留目前的圖片" }
    end
  end
end
