# frozen_string_literal: true

# Pins the default theme preset into every year that has not set its colours, so a past year keeps
# the colours it was shown in when the default preset changes. A colour a year set stays.
module ThemeBackfill
  module_function

  # The number of sites given a colour.
  def pin!(dry_run: false)
    colors = ThemePreset.find(ThemePreset::DEFAULT).options
    Site.find_each.count do |site|
      blank = colors.reject { |name, _| site.public_send(name).present? }
      next false if blank.empty?

      site.update!(blank) unless dry_run
      true
    end
  end
end
