# frozen_string_literal: true

# @display theme front
# @display max_width 540px
# A session in the agenda: its own time, subject, speakers, language and tags.
#
# - Level: Part of Agenda
# - Kind: Domain
# - Used in: app/components/agenda_time_component.rb
class AgendaSessionComponentPreview < ViewComponent::Preview
  # A session with its own time, speakers, language and tags; the subject links to the first speaker.
  def default
    agenda = Agenda.new(subject: "廟會、老街與點擊開發", begin_at: "16:30", end_at: "17:00", language: "ZH")
    agenda.speakers.build(name: "王小明", slug: "wang")
    agenda.speakers.build(name: "Alex Chen", slug: "alex-chen")
    agenda.tags.build(name: "Design")
    agenda.tags.build(name: "Indie")
    render_in_cell(agenda)
  end

  # A session translated into another language, shown as "original → translation".
  def translated
    agenda = Agenda.new(subject: "Shipping a Console Port", language: "EN", translated_language: "ZH")
    agenda.speakers.build(name: "Alex Chen", slug: "alex-chen")
    render_in_cell(agenda)
  end

  # A session with only a subject: no time, speakers, language or tags, so the subject is plain text.
  def subject_only
    render_in_cell(Agenda.new(subject: "開幕"))
  end

  private

  def render_in_cell(agenda)
    render_with_template(template: "agenda_session_component_preview/cell", locals: { agenda: })
  end
end
