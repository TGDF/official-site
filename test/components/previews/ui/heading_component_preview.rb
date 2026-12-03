# frozen_string_literal: true

module Ui
  # @display theme front
  class HeadingComponentPreview < ViewComponent::Preview
    # @param size select { choices: ["4xl", "3xl", "2xl", "xl", "lg"] }
    # @param tone select { choices: [default, primary] }
    # @param weight select { choices: [semibold, bold] }
    def default(size: "3xl", tone: :default, weight: :semibold)
      render(Ui::HeadingComponent.new(level: 1, size:, tone: tone.to_sym, weight: weight.to_sym)) { "Taipei Game Developers Forum" }
    end
  end
end
