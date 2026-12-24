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
    # The buttons each site draws, named by what they are for, with the label or icon each one carries.
    USES = {
      admin: {
        save: { variant: :primary, size: :md, label: "儲存" }, sign_in: { variant: :primary, size: :lg, label: "登入" },
        cancel: { variant: :outline, size: :md, label: "取消" }, confirm_delete: { variant: :destructive, size: :md, label: "刪除" },
        row_action: { variant: :ghost, size: :sm, icon: "edit", label: "編輯" },
        row_delete: { variant: :ghost_destructive, size: :sm, icon: "trash", label: "刪除" },
        colour_preset: { variant: :outline, size: :sm, label: "依品牌色建議滑過色" }, secondary_action: { variant: :ghost, size: :md, label: "取消" },
        sidebar_toggle: { variant: :ghost, size: :lg, icon: "bars", aria: { label: "切換選單" } }
      },
      front: {
        header_action: { variant: :primary, size: :md, label: "購票" },
        header_menu: { variant: :outline, size: :sm, icon: "bars", aria: { label: "選單" } },
        read_more: { variant: :primary, size: :md, label: "了解更多" }, buy_ticket: { variant: :primary, size: :xl, label: "立即購票" }
      }
    }.freeze

    # Each button the admin draws, by what it is for.
    # @display theme admin
    # @param use select {{ Ui::ButtonComponentPreview::USES[:admin].keys }}
    def default(use: :save)
      button(USES[:admin].fetch(use.to_sym))
    end

    # Each button the front draws, by what it is for; the call to action scenario shows buying a ticket on its strip.
    # @display theme front
    # @param use select {{ Ui::ButtonComponentPreview::USES[:front].keys }}
    def front(use: :header_action)
      button(USES[:front].fetch(use.to_sym))
    end

    # A form's submit and its cancel link side by side, the same height and weight.
    # @display theme admin
    def form_actions
      render_with_template
    end

    # A table row's actions: links with an icon before the label, and a delete that submits
    # with a method after a confirmation.
    # @display theme admin
    def row_actions
      render_with_template
    end

    # A button that cannot be pressed.
    def disabled
      render(Ui::ButtonComponent.new(disabled: true)) { "儲存" }
    end

    # The admin sign-in button, as wide as its form (448px less its padding).
    # @display max_width 400px
    # @display theme admin
    def block
      button(USES[:admin][:sign_in], type: "submit", class: "w-full")
    end

    # The front's call to action at the foot of a ticket, plan or streaming card on the brand
    # strip, whose inverse scope turns it white.
    # @display theme front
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
