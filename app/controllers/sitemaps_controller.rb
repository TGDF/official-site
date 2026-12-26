# frozen_string_literal: true

class SitemapsController < ApplicationController
  def show
    # The default language lives at the path without a prefix; a prefixed one redirects there
    @locales = [ nil ] + (I18n.available_locales - [ I18n.default_locale ])
    @news = current_site.open?(:news) ? News.published : News.none
    @speakers = current_site.announced?(:speakers) ? Speaker.all : Speaker.none
  end
end
