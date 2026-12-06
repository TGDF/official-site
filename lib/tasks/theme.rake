# frozen_string_literal: true

namespace :theme do
  desc "Pin the default theme colours into every site that has not set them (pass true for a dry run)"
  task :pin, [ :dry_run ] => :environment do |_t, args|
    dry_run = args[:dry_run] == "true"
    puts "(DRY RUN - no changes will be made)" if dry_run

    count = ThemeBackfill.pin!(dry_run:)
    puts dry_run ? "Would pin #{count} site(s)." : "Pinned #{count} site(s)."
  end
end
