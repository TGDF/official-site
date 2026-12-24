# frozen_string_literal: true

module Ui
  # @logical_path molecules
  # Controls acting on one view, on ui-sdk Toolbar: Tab enters it once and the arrow keys move between
  # its buttons and links. The agenda editor's day and slot actions are to sit in one.
  #
  # - Level: Molecule
  # - Kind: Actions
  # - Used in: none yet; the agenda editor is to render it
  class ToolbarComponentPreview < ViewComponent::Preview
    # The agenda editor's actions: links that open a form in its dialog.
    def default
      render_with_template
    end
  end
end
