# frozen_string_literal: true

module Ui
  # @logical_path atoms
  #
  # A video, a stream or a form from another site, in a frame across its container: a video at 16:9,
  # a form as tall as its page reports.
  #
  # - Level: Atom
  # - Kind: Media
  # - Used in: the night market's Twitch block (`block_component`), the call for proposals
  #   (`proposal_form_component`) and the indie space form (`indie_spaces/index`)
  class EmbedComponentPreview < ViewComponent::Preview
    # Each kind stands in for the other site's page, and says what would be there.
    PAGE = "<body style='margin:0;height:100vh;display:grid;place-content:center;text-align:center;font:16px/1.75 sans-serif;%s'>" \
           "<b style='font-size:24px'>%s</b>%s"
    PAGES = {
      video: format(PAGE, "background:black;color:white", "▶ 別的網站的影片或直播", "例如 Twitch。固定 16:9，寬度跟著頁面"),
      form: format(PAGE, "background:#e5e7eb;color:#374151", "別的網站的問卷", "例如投稿表單。整塊灰底都是它的範圍，高度跟著問卷內容，不會出現捲軸")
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
