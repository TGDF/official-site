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
    # A `<button>` on each axis; the admin uses primary and outline at md, ghost at sm, primary at lg
    # spanning the sign-in form, and destructive for the alert dialog's confirm.
    # On the front's primary strip the primary button turns white; see the call to action scenario.
    # @param variant select {{ DesignSystem.registry.values(:button, :variant) }}
    # @param size select {{ DesignSystem.registry.values(:button, :size) }}
    # @param shape select {{ DesignSystem.registry.values(:button, :shape) }}
    # @param text text
    def default(variant: :primary, size: :md, shape: :control, text: "儲存")
      render(Ui::ButtonComponent.new(variant: variant.to_sym, size: size.to_sym, shape: shape.to_sym)) { text }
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
      render(Ui::ButtonComponent.new(type: "submit", size: :lg, class: "w-full")) { "登入" }
    end

    # The read more link under a news summary: inline at body size, square.
    # @display theme front
    def read_more
      render_with_template
    end

    # The front's call to action at the foot of a ticket, plan or streaming card on the primary
    # strip: primary, which the strip's inverse scope turns white, xl and pill.
    # @display theme front
    def call_to_action
      render_with_template
    end
  end
end
