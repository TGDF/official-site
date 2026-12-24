# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A button, or a link that looks like one; with a method it submits a form. Colour, size and
  # shape are separate axes, so changing one leaves the others' classes alone.
  #
  # - Level: Atom
  # - Kind: Actions
  # - Used in: admin form actions (`f.submit` and each form's cancel), admin table row actions,
  #   the alert dialog's cancel and destructive confirm (`alert_dialog_component`),
  #   the admin sign-in button, `app/components/news_item_component.html.erb` (read more), and the
  #   ticket, plan and streaming cards (`pass_component`, `plan_component`, `streaming_track_component`)
  class ButtonComponentPreview < ViewComponent::Preview
    # The buttons each site draws, named by what they are for.
    USES = {
      admin: {
        save: { variant: :primary, size: :md, shape: :control }, sign_in: { variant: :primary, size: :lg, shape: :control },
        cancel: { variant: :outline, size: :md, shape: :control }, confirm_delete: { variant: :destructive, size: :md, shape: :control },
        row_action: { variant: :ghost, size: :sm, shape: :control }, row_delete: { variant: :ghost_destructive, size: :sm, shape: :control },
        colour_preset: { variant: :outline, size: :sm, shape: :control }, secondary_action: { variant: :ghost, size: :md, shape: :control },
        sidebar_toggle: { variant: :ghost, size: :lg, shape: :control }
      },
      front: {
        header_action: { variant: :primary, size: :md, shape: :control }, header_menu: { variant: :outline, size: :sm, shape: :control },
        read_more: { variant: :primary, size: :inline, shape: :square }, buy_ticket: { variant: :primary, size: :xl, shape: :pill }
      }
    }.freeze

    # Each button the admin draws, by what it is for.
    # @display theme admin
    # @param use select {{ Ui::ButtonComponentPreview::USES[:admin].keys }}
    # @param text text
    def default(use: :save, text: "儲存")
      render(Ui::ButtonComponent.new(**USES[:admin].fetch(use.to_sym))) { text }
    end

    # Each button the front draws, by what it is for; the call to action scenario shows buying a ticket on its strip.
    # @display theme front
    # @param use select {{ Ui::ButtonComponentPreview::USES[:front].keys }}
    # @param text text
    def front(use: :header_action, text: "立即購票")
      render(Ui::ButtonComponent.new(**USES[:front].fetch(use.to_sym), href: "#")) { text }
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
      render(Ui::ButtonComponent.new(type: "submit", **USES[:admin][:sign_in], class: "w-full")) { "登入" }
    end

    # The front's call to action at the foot of a ticket, plan or streaming card on the brand
    # strip, whose inverse scope turns it white.
    # @display theme front
    def call_to_action
      render_with_template
    end
  end
end
