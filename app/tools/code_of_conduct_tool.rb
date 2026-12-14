# frozen_string_literal: true

class CodeOfConductTool < ApplicationTool
  self.title = "Code of conduct"
  self.section = :code_of_conduct
  self.description = <<~TEXT.squish
    The code of conduct every attendee, speaker, sponsor and volunteer agrees to: what counts as
    harassment, how to report it, the session entry rules, and the photography and recording policy.
    Use it for questions about conduct, safety or recording at the event.
  TEXT

  def read(**) = render(template: "pages/coc")
end
