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
    # Each kind stands in for the other site's page: a player, or a form's fields.
    PAGES = {
      video: "<body style='margin:0;height:100vh;display:grid;place-items:center;background:black;color:white;font:24px sans-serif'>▶ 直播或影片，固定 16:9",
      form: "<body style='font:16px sans-serif'><h2>外部問卷</h2><p>姓名<br><input></p><p>意見<br><textarea></textarea></p><button>送出</button>"
    }.freeze

    # Another site's page inside ours: a stream or video at 16:9, or a form at its starting height.
    # The site draws only the frame; what is inside belongs to the other site.
    # @param kind select {{ DesignSystem.registry.values(:embed, :kind) }}
    def default(kind: :video)
      page = "data:text/html;charset=utf-8,#{ERB::Util.url_encode(PAGES.fetch(kind.to_sym))}"
      render(Ui::EmbedComponent.new(src: page, title: "Twitch tgdf", kind: kind.to_sym, height: 539))
    end
  end
end
