# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# One of a speaker's sessions on their page, on the strip: its title, when it runs or TBA, the
# language it is given in with how it is translated, and its description.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/speakers/show.html.erb
class SessionItemComponentPreview < ViewComponent::Preview
  # A session in the agenda given in English with Chinese subtitles, then one not yet in a slot.
  def default
    day = Day.new(label: "Day 2", date: Date.new(2026, 7, 16))
    sessions = [ day.slots.build(starts_at: "11:00", ends_at: "12:00").build_session(subject: "遊戲創作者的商業成功指南", language: "EN", translated_language: "ZH", translated_type: "subtitle"),
                 Session.new(subject: "跨文化團隊的美術方向", language: "ZH") ]
    sessions.each { it.description = "<p>本場議程將以務實的角度，探討如何協助開發者本身與其作品爭取最高的成功機會。</p>" }
    render_with_template(locals: { sessions: })
  end
end
