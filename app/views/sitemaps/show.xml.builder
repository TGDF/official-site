# frozen_string_literal: true

xml.instruct!
xml.urlset(xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9") do
  @locales.each do |locale|
    pages = { home: root_url(lang: locale), news: news_index_url(lang: locale), speakers: speakers_url(lang: locale),
              agenda: agenda_url(lang: locale), sponsors: sponsors_url(lang: locale),
              indie_spaces: indie_spaces_url(lang: locale) }
    pages.each do |section, page|
      xml.url { xml.loc(page) } if current_site.open?(section)
    end

    @news.each do |news|
      xml.url do
        xml.loc(news_url(news, lang: locale))
        xml.lastmod(news.updated_at.iso8601)
      end
    end

    @speakers.each do |speaker|
      xml.url do
        xml.loc(speaker_url(speaker, lang: locale))
        xml.lastmod(speaker.updated_at.iso8601)
      end
    end
  end
end
