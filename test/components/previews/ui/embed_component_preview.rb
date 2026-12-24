# frozen_string_literal: true

module Ui
  # @logical_path atoms
  # @display theme front
  #
  # A video, a stream or a form from another site, in a frame across its container: a video at 16:9,
  # a form as tall as its page reports.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: the night market's Twitch block (`block_component`), the call for proposals
  #   (`proposal_form_component`) and the indie space form (`indie_spaces/index`)
  class EmbedComponentPreview < ViewComponent::Preview
    # Stands in for the other site's page, so the frame's box can be seen.
    PAGE = "data:text/html,<body style='background:lightgray;font-family:sans-serif'>Embedded page"

    # A stream at 16:9, or a form at its starting height.
    # @param kind select {{ DesignSystem.registry.values(:embed, :kind) }}
    def default(kind: :video)
      render(Ui::EmbedComponent.new(src: PAGE, title: "Twitch tgdf", kind: kind.to_sym, height: 539))
    end
  end
end
