# frozen_string_literal: true

namespace :rich_text do
  desc "Copy legacy rich text HTML into Action Text, skipping rows that exist (pass true for a dry run)"
  task :move, [ :dry_run ] => :environment do |_t, args|
    dry_run = args[:dry_run] == "true"
    puts "(DRY RUN - no changes will be made)" if dry_run

    count = LegacyRichText.move!(dry_run:)
    puts dry_run ? "Would copy #{count} rich text(s)." : "Copied #{count} rich text(s)."
  end

  desc "List legacy rich text values that Action Text does not hold verbatim"
  task verify: :environment do
    differences = LegacyRichText.differences
    differences.each { |entry| puts "#{entry.record_type}##{entry.record_id} #{entry.name} #{entry.locale.inspect}" }
    puts "#{differences.size} difference(s)."
    exit 1 if differences.any?
  end
end
