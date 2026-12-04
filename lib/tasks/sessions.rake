# frozen_string_literal: true

namespace :sessions do
  desc "Remove the speakerless sessions that held breaks on the old time rows"
  task remove_breaks: :environment do
    removed = BreakSessions.remove!
    puts "Removed: #{removed.values.sum}"
    removed.sort_by { -_2 }.each { |subject, count| puts "#{count}\t#{subject}" }
  end
end
