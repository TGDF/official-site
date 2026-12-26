# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # What a place shows with nothing in it: a sentence saying so, what comes next and, where the person
  # may add the first entry, the button that adds it.
  #
  # - Level: Molecule
  # - Kind: Frames
  # - Used in: `templates/list_component`, `templates/workspace_component`, `agenda/editor_component`,
  #   `plan_list_component`, `submission_form_component` and the front pages without content yet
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

    # What the front says until there is something to show, on the ground of what will fill it.
    # @param variant select {{ DesignSystem.registry.values(:surface, :variant) }}
    def with_description(variant: :muted)
      render(Ui::EmptyStateComponent.new(variant: variant.to_sym, description: "公布後會更新在這裡")) { "講者名單尚未公布" }
    end
  end
end
