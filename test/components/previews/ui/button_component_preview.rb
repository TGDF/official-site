# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A button, or a link that looks like one; with a method it submits a form. How prominent it is, its
  # colour and its size are separate axes, so changing one leaves the others alone.
  #
  # - Level: Atom
  # - Kind: Actions
  # - Used in: form actions, row actions, dialogs, toolbars, news items and ticket cards
  class ButtonComponentPreview < ViewComponent::Preview
    # A button at each prominence, colour and size, with or without an icon before its label.
    # @param variant select {{ DesignSystem.registry.values(:button, :variant) }}
    # @param tone select {{ DesignSystem.registry.values(:button, :tone) }}
    # @param size select {{ DesignSystem.registry.values(:button, :size) }}
    # @param icon toggle
    # @param label text
    def default(variant: :primary, tone: :default, size: :md, icon: false, label: "儲存")
      render(Ui::ButtonComponent.new(variant: variant.to_sym, tone: tone.to_sym, size: size.to_sym, icon: (icon ? "check" : nil))) { label }
    end

    # An icon alone, centred in the button and named for assistive technology.
    # @param size select {{ DesignSystem.registry.values(:button, :size) }}
    def icon_only(size: :md)
      render(Ui::ButtonComponent.new(variant: :ghost, size: size.to_sym, icon: "bars", aria: { label: "切換選單" }))
    end

    # A button that cannot be pressed.
    # @param variant select {{ DesignSystem.registry.values(:button, :variant) }}
    def disabled(variant: :primary)
      render(Ui::ButtonComponent.new(variant: variant.to_sym, disabled: true)) { "儲存" }
    end
  end
end
