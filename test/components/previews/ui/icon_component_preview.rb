# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # A Lucide icon, hidden from assistive technology; the text beside it names it. A size is its square
  # box: `sm` 12px, `md` 16px, `lg` 20px.
  #
  # - Level: Atom
  # - Kind: Text
  # - Used in: buttons, menus, selects, the admin sidebar and file inputs (`md`), checkboxes (`sm`), alerts, toasts
  #   and the menu toggles (`lg`)
  class IconComponentPreview < ViewComponent::Preview
    # An icon by itself, at each size and tone.
    # @param name text
    # @param size select {{ DesignSystem.registry.values(:icon, :size) }}
    # @param tone select {{ DesignSystem.registry.values(:icon, :tone) }}
    def default(name: "square-pen", size: :md, tone: :inherit)
      render(Ui::IconComponent.new(name:, size: size.to_sym, tone: tone.to_sym))
    end

    # An icon at the text's own size, as before a news date.
    def beside_text
      render_with_template
    end
  end
end
