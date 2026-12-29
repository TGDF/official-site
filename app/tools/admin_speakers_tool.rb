# frozen_string_literal: true

class AdminSpeakersTool < SpeakersTool
  include AdminTool

  self.description = <<~TEXT.squish
    Every speaker of a year, whether announced or not: list gives each one's name, title, slug and
    sessions with their times, and names the fields that have no English; get gives one speaker's
    biography with their sessions in full. Take the slug that get needs from list.
  TEXT

  private

  def speakers = Speaker.with_schedule.with_rich_text_translations
end
