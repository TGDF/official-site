# frozen_string_literal: true

module Admin
  module SectionStatusesHelper
    # What a section holds, in the words of its records: "53 位", or that there are none yet.
    def section_holds(section, count)
      return t("admin.section_statuses.holds.nothing", name: t("admin.section_statuses.holds.names.#{section}")) if count.zero?

      t("admin.section_statuses.holds.#{section}", number: count, days: Day.count)
    end
  end
end
