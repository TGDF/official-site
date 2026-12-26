# frozen_string_literal: true

module Admin
  module PageHelper
    # A form's dialog inside the turbo-frame that loaded it, so the form opens over the agenda
    # editor. Given the record's path as `destroy:`, the dialog offers to delete it beside its
    # title, outside the form, so a save never carries the delete's method.
    def admin_form_panel(title, destroy: nil, &)
      turbo_frame_tag(turbo_frame_request_id) do
        render(Ui::DialogComponent.new(title:, close: t("admin.shared.close"))) do |dialog|
          dialog.with_action { admin_destroy_button(destroy) } if destroy
          capture(&)
        end
      end
    end

    # Deletes a record after the admin confirms, shown as a trash icon its tooltip and
    # assistive technology name.
    def admin_destroy_button(path)
      render Ui::ButtonComponent.new(variant: :ghost, tone: :destructive, size: :sm, icon: "trash-2", href: path, method: :delete,
                                     confirm: t("admin.shared.destroy_confirm"), title: t("admin.shared.destroy"), aria: { label: t("admin.shared.destroy") })
    end

    # Switches the locale a translated record is edited in.
    def admin_locale_navtab
      render Ui::TabsComponent.new(label: t("admin.shared.resource_locale")) do |tabs|
        I18n.available_locales.each do |locale|
          tabs.with_tab(href: url_for(resource_locale: locale), selected: locale.to_s == admin_current_resource_locale.to_s) do
            locale.to_s.upcase
          end
        end
      end
    end
  end
end
