# frozen_string_literal: true

# SubmissionForm: where the year takes entries, a call for `:proposal`s or the `:indie_game`s of its space: a
# description above the JotForm form on a panel, both beside the title from lg. Until there is a form the panel
# says the entries are not open yet. The form reports its height to the frame `JotFormIFrame` through
# application.js, which the form Embed grows to.
class SubmissionFormComponent < ViewComponent::Base
  include LooksHelper

  # The form's height before it reports its own.
  HEIGHT = 539

  def initialize(kind:, src:, description: nil)
    super()
    @kind = kind
    @src = src
    @description = description
  end

  def description?
    @description.present?
  end

  private

  def text(key) = t(".#{@kind}.#{key}")
end
