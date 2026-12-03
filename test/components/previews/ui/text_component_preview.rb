# frozen_string_literal: true

module Ui
  # @display theme front
  class TextComponentPreview < ViewComponent::Preview
    # @param tone select { choices: [default, muted, subtle, primary] }
    # @param size select { choices: [base, xs, sm, lg, xl] }
    def default(tone: :muted, size: :base)
      render(Ui::TextComponent.new(tone: tone.to_sym, size: size.to_sym)) { "Sr. Game Engineer" }
    end
  end
end
