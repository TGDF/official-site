# frozen_string_literal: true

module Admin
  class BaseController < ::ApplicationController
    default_form_builder Ui::FormBuilder

    prepend_before_action :remember_return_url, unless: :admin_user_signed_in?
    before_action :authenticate_admin_user!
    before_action :require_passkey!
    before_action :require_tenant_site!
    helper_method :admin_current_resource_locale, :navbar_sites

    def admin_current_resource_locale
      save_admin_resource_locale

      (([ cookies[:resource_locale]&.to_sym ] & I18n.available_locales).first ||
       I18n.default_locale).to_s
    end

    def ensure_site_created!; end

    private

    # A form the agenda editor opened in a dialog is done once it saves: the editor reloads in
    # place and the dialog goes with the old page, and the reloaded page shows the flash messages.
    # The refresh carries no request id, which would make the page that sent the form ignore it as
    # its own.
    def close_dialog_or_redirect_to(url, **flash_messages)
      return redirect_to(url, **flash_messages) unless turbo_frame_request?

      flash.update(flash_messages.compact)
      render turbo_stream: turbo_stream.refresh(request_id: nil)
    end

    # A change that went through says so, named by what it changed; the action names the change.
    def notice_for(record)
      t("admin.shared.notices.#{action_name}", model: record.model_name.human)
    end

    # Day, room and slot forms open only in the agenda editor's dialog; one asked for on its own
    # shows the editor at the day it belongs to.
    def open_in_agenda_editor(day_id = nil)
      redirect_to admin_agenda_path(day: day_id) unless turbo_frame_request?
    end

    def navbar_sites
      @navbar_sites ||= Site.recent.limit(5)
    end

    # Sign-in happens on the default domain, which returns here afterwards.
    def remember_return_url
      session[:admin_return_url] = request.url if request.get? || request.head?
    end

    # An administrator signed in through an enrollment link has no passkey yet and must
    # register one before anything else; registration moves to the default domain on its own.
    def require_passkey!
      return if current_admin_user.passkeys.exists?

      redirect_to new_admin_user_passkey_path
    end

    def require_super_admin!
      return if current_admin_user.super_admin?

      redirect_to admin_root_path, alert: t("admin.errors.super_admin_only")
    end

    def require_tenant_site!
      return if tenant_site?

      redirect_to admin_root_path, alert: t("admin.errors.tenant_only")
    end

    def save_admin_resource_locale
      return if params[:resource_locale].blank?

      cookies[:resource_locale] = params[:resource_locale]
    end
  end
end
