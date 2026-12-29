# frozen_string_literal: true

class AdminSpeakersTool < SpeakersTool
  include AdminTool

  private

  def speakers = Speaker.with_schedule.with_rich_text_translations
end
