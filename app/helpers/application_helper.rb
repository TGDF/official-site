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

  # The slide whose picture is the year's key visual on every page: the home page's first.
  def key_slide
    return @key_slide if defined?(@key_slide)

    @key_slide = Slider.localized.home.with_attached_image.first
  end

  # What a front page's Hero shows beside its title: the trail to the page and the year's key visual, or the
  # page's own `slide`.
  def page_hero(title: nil, word: nil, slide: nil)
    { title:, word:, breadcrumbs:, slide: slide || key_slide, variant: current_site.slider_variant }
  end

  # The year's own colours for the theme slots it sets, which outrank the theme's defaults on <body>.
  def palette_style
    current_site&.palette.to_h.map { |slot, color| "--theme-#{slot}: #{color}" }.join("; ").presence
  end
end
