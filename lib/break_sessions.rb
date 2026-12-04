# frozen_string_literal: true

# Breaks such as check-in and lunch were kept as speakerless sessions on the old
# time rows. Slots now hold them as titles, so these sessions only clutter the
# unscheduled list. The old time column is what tells a break from a talk still
# waiting for its speakers, so they go before that column does.
module BreakSessions
  module_function

  # remove! reads it outside any site, so it reaches every year.
  def scope = Session.where.missing(:session_speakers).where.not(time_id: nil).where(slot_id: nil)

  # Destroys every break with its description and tags in one transaction, and
  # returns how many went, by subject.
  def remove!
    ActsAsTenant.without_tenant do
      Session.transaction do
        scope.to_a.each(&:destroy!).map { |session| session.subject.to_s }.tally
      end
    end
  end
end
