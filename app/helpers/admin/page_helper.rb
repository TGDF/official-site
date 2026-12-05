# frozen_string_literal: true

module Admin
  module PageHelper
    # A form page's panel: a card on its own page, or a dialog when a turbo-frame loads the page,
    # as the agenda editor does, so the form opens over the editor.
    def admin_form_panel(title, &)
      return render(Ui::CardComponent.new(title:)) { capture(&) } unless turbo_frame_request?

      turbo_frame_tag(turbo_frame_request_id) do
        render(Ui::DialogComponent.new(title:, close: t("admin.shared.close"))) { capture(&) }
      end
    end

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
