# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A button, or a link that looks like one; with a method it submits a form. Colour and
  # size are separate axes, so changing one leaves the other's classes alone.
  #
  # - Level: Atom
  # - Kind: Actions
  # - Used in: admin form actions (`f.submit` and each form's cancel), admin table row actions,
  #   the alert dialog's cancel and destructive confirm (`alert_dialog_component`),
  #   the admin sign-in button, `app/components/news_item_component.html.erb` (read more), and the
  #   ticket, plan and streaming cards (`pass_component`, `plan_component`, `streaming_track_component`)
  class ButtonComponentPreview < ViewComponent::Preview
    # The buttons the site draws, named by what one is for: one for each look, with the label or icon it carries.
    USES = {
      save: { variant: :primary, size: :md, label: "儲存" }, sign_in: { variant: :primary, size: :lg, label: "登入" },
      buy_ticket: { variant: :primary, size: :xl, label: "立即購票" }, cancel: { variant: :outline, size: :md, label: "取消" },
      fill_colours: { variant: :outline, size: :sm, label: "依品牌色建議滑過色" },
      confirm_delete: { variant: :destructive, size: :md, label: "刪除" }, sign_out: { variant: :ghost, size: :md, label: "登出" },
      row_action: { variant: :ghost, size: :sm, icon: "edit", label: "編輯" },
      row_delete: { variant: :ghost_destructive, size: :sm, icon: "trash", label: "刪除" },
      open_menu: { variant: :ghost, size: :lg, icon: "bars", aria: { label: "切換選單" } }
    }.freeze

    # Each button, by what it is for.
    # @param use select {{ Ui::ButtonComponentPreview::USES.keys }}
    def default(use: :save)
      button(USES.fetch(use.to_sym))
    end

    # A form's submit and its cancel link side by side, the same height and weight.
    def form_actions
      render_with_template
    end

    # A table row's actions: links with an icon before the label, and a delete that submits
    # with a method after a confirmation.
    def row_actions
      render_with_template
    end

    # A button that cannot be pressed.
    def disabled
      render(Ui::ButtonComponent.new(disabled: true)) { "儲存" }
    end

    # The admin sign-in button, as wide as its form (448px less its padding).
    # @display max_width 400px
    def block
      button(USES[:sign_in], type: "submit", class: "w-full")
    end

    # The call to action at the foot of a ticket, plan or streaming card on the brand
    # strip, whose inverse scope turns it white.
    def call_to_action
      render_with_template
    end

    private

    def button(use, **html)
      label = use[:label]
      render(Ui::ButtonComponent.new(**use.except(:label), **html).then { label ? it.with_content(label) : it })
    end
  end
end
