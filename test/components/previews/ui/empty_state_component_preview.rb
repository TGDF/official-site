# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # @display theme admin
  # What a list shows with nothing in it: a sentence saying so and, where the person may add the
  # first entry, the button that adds it. Its card is drawn as an empty place.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: none yet; lists adopt it in place of an empty table
  class EmptyStateComponentPreview < ViewComponent::Preview
    # An empty list the person can add to.
    # @param message text
    def default(message: "尚無新聞")
      render_with_template(template: "ui/empty_state_component_preview/with_action", locals: { message: })
    end

    # An empty list nothing can be added to from here.
    def without_action
      render(Ui::EmptyStateComponent.new) { "尚無報名資料" }
    end

    # The same empty list in the front theme.
    # @display theme front
    def front
      render_with_template(template: "ui/empty_state_component_preview/with_action", locals: { message: "尚無新聞" })
    end
  end
end
