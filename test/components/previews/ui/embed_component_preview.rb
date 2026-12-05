# frozen_string_literal: true

module Ui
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
    # A stream at 16:9, or a form at its starting height.
    # @param kind select {{ %i[video form] }}
    def default(kind: :video)
      render(Ui::EmbedComponent.new(src: "about:blank", title: "Twitch tgdf", kind: kind.to_sym, height: 539))
    end

    # The stream in the admin theme, which a shared atom renders in as well.
    # @display theme admin
    def admin
      render(Ui::EmbedComponent.new(src: "about:blank", title: "Twitch tgdf"))
    end
  end
end
