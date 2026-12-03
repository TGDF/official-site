# frozen_string_literal: true

module Ui
  # @display theme front
  class ProseComponentPreview < ViewComponent::Preview
    # @param width select { choices: [full, readable] }
    # @param tone select { choices: [default, inverse] }
    def default(width: :full, tone: :default)
      render(Ui::ProseComponent.new(width: width.to_sym, tone: tone.to_sym)) do
        "<h2>Session</h2><p>Rich text from the editor, set with the typography plugin.</p>".html_safe
      end
    end
  end
end
