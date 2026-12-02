# frozen_string_literal: true

module System
  module Admin
    module SponsorData
      def create_sponsor_levels(*names)
        names.each { |name| SponsorLevel.create!(name:) }
      end

      # The level is created when no level has that name yet.
      def create_sponsor(name, level:)
        level = SponsorLevel.i18n.find_by(name: level) || SponsorLevel.create!(name: level)
        Sponsor.create!(name:, level:, logo: fixture_file_upload("TGDF.png"))
      end
    end
  end
end
