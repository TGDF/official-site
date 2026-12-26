# frozen_string_literal: true

# @logical_path molecules
# @display theme front
# One of a speaker's sessions on their page, on a quiet card: its day or TBA on a ribbon, its title, its
# date, time and rooms, how it is interpreted when it is, its tags and its description.
#
# - Level: Domain Molecule
# - Kind: Domain
# - Used in: app/views/speakers/show.html.erb
class SessionItemComponentPreview < ViewComponent::Preview
  # A session in the agenda, given in English with Chinese subtitles.
  def default
    slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00")
    slot.rooms.build(name: "201")
    render_item(slot.build_session(subject: "遊戲創作者的商業成功指南", language: "EN", translated_language: "ZH", translated_type: "subtitle", tags: [ Tag.new(name: "遊戲設計") ]))
  end

  # A session not yet in a slot shows TBA for its time.
  def unscheduled
    render_item(Session.new(subject: "跨文化團隊的美術方向", language: "ZH"))
  end

  # A session whose day, time and rooms are kept back until the agenda is announced.
  def tba
    slot = Day.new(label: "Day 2", date: Date.new(2026, 7, 16)).slots.build(starts_at: "11:00", ends_at: "12:00")
    render_item(slot.build_session(subject: "遊戲創作者的商業成功指南", language: "EN", translated_language: "ZH", translated_type: "subtitle"), tba: true)
  end

  private

  def render_item(session, **)
    session.description = "<p>本場議程將以務實的角度，探討如何協助開發者本身與其作品爭取最高的成功機會。</p>"
    render(SessionItemComponent.new(session:, **))
  end
end
