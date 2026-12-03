# frozen_string_literal: true

module Admin
  module PageHelper
    # Switches the locale a translated record is edited in.
    def admin_locale_navtab
      render Ui::SegmentedNavComponent.new(label: t("admin.shared.resource_locale")) do |nav|
        I18n.available_locales.each do |locale|
          nav.with_item(href: url_for(resource_locale: locale), current: locale.to_s == admin_current_resource_locale.to_s) do
            locale.to_s.upcase
          end
        end
      end
    end
  end
end
