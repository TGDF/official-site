# frozen_string_literal: true

module Admin
  module PageHelper
    # A form page's panel: a card on its own page, or a dialog when a turbo-frame loads the page,
    # as the agenda editor does, so the form opens over the editor. Given the record's path as
    # `destroy:`, the panel offers to delete it beside its title, outside the form, so a save never
    # carries the delete's method.
    def admin_form_panel(title, destroy: nil, &)
      delete = destroy && admin_destroy_button(destroy)
      unless turbo_frame_request?
        return render(Ui::CardComponent.new(title:)) do
          tag.div(class: "space-y-6") { safe_join([ (tag.div(delete, class: "flex justify-end") if delete), capture(&) ].compact) }
        end
      end

      turbo_frame_tag(turbo_frame_request_id) do
        render(Ui::DialogComponent.new(title:, close: t("admin.shared.close"))) do |dialog|
          dialog.with_action { delete } if delete
          capture(&)
        end
      end
    end

    # Deletes a record after the admin confirms, shown as a trash icon its tooltip and
    # assistive technology name.
    def admin_destroy_button(path)
      render Ui::ButtonComponent.new(variant: :ghost_destructive, size: :sm, icon: "trash", href: path, method: :delete,
                                     confirm: t("admin.shared.destroy_confirm"), title: t("admin.shared.destroy"), aria: { label: t("admin.shared.destroy") })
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
