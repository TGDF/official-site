# frozen_string_literal: true

module ApplicationHelper
  def site_name
    current_site.name || t("site_name")
  end

  def alternate_langs
    capture do
      concat alternate_lang
      I18n.available_locales.each do |locale|
        concat alternate_lang(locale)
      end
    end
  end

  def alternate_lang(lang = nil)
    tag.link(rel: "alternate",
             hreflang: lang || "x-default",
             href: url_for(lang:, only_path: false))
  end

  # The year's own colours for the theme slots it sets, which outrank the theme's defaults on <body>.
  def palette_style
    current_site.palette.map { |slot, color| "--theme-#{slot}: #{color}" }.join("; ").presence
  end

  def display_buy_ticket_button?
    current_site.ticket_buy_link.present? && !current_site.streaming_enabled?
  end
end
