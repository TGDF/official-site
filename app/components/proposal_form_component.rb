# frozen_string_literal: true

# ProposalForm: the call for proposals, its description above the JotForm form on a panel, both beside its title from lg. The form reports its
# height to the frame `JotFormIFrame` through application.js, which the form Embed grows to.
class ProposalFormComponent < ViewComponent::Base
  include LooksHelper

  # The form's height before it reports its own.
  HEIGHT = 539

  def initialize(src:, description: nil)
    super()
    @src = src
    @description = description
  end

  def description?
    @description.present?
  end
end
