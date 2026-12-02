# frozen_string_literal: true

module System
  module Admin
    module SponsorData
      def create_sponsor_levels(*names)
        names.each { |name| SponsorLevel.create!(name:) }
      end

      def create_sponsor(name, level:)
        Sponsor.create!(name:, level: SponsorLevel.i18n.find_by!(name: level), logo: fixture_file_upload("TGDF.png"))
      end
    end
  end
end
