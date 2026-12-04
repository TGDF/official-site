# frozen_string_literal: true

namespace :slots do
  desc "Rebuild every slot from the agenda's time rows, listing the placements that need a look"
  task backfill: :environment do
    result = SlotBackfill.run!
    slots = result.slots

    puts "Slots: #{slots.size} (sessions #{slots.count(&:session_id)}, titles only #{slots.count(&:title)}, " \
         "merged breaks #{slots.count { _1.placements.size > 1 }})"
    puts "Rules: #{result.placements.map(&:rule).tally.map { "#{_1} #{_2}" }.join(', ')}"
    puts "Unscheduled sessions: #{result.unscheduled_ids.join(', ').presence || 'none'}"
    result.placements.reject { %i[own label].include?(_1.rule) }.sort_by { [ _1.site_id, _1.day_id, _1.starts_at ] }.each do |placement|
      puts [ "REVIEW", placement.rule, placement.site_id, placement.day_id, placement.session_id,
             format("%02d:%02d-%02d:%02d", *placement.starts_at.divmod(60), *placement.ends_at.divmod(60)),
             placement.subject.values.first.to_s[0, 30] ].join("\t")
    end
  rescue SlotBackfill::Unplaceable, SlotBackfill::SlotsLive => e
    abort "Nothing written: #{e.message}"
  end
end
