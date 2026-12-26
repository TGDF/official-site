# frozen_string_literal: true

module NavigationItem
  extend ActiveSupport::Concern

  included do
    helper_method :primary_menu_items
    helper_method :secondary_menu_items
  end

  def primary_menu_items # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    [
      { name: t("shared.nav.home"), path: root_path, visible: !current_site.calls_for_submissions?(:home) },
      { name: t("shared.nav.news"), path: news_index_path, visible: current_site.open?(:news) },
      { name: t("shared.nav.speakers"), path: speakers_path, visible: current_site.open?(:speakers) },
      { name: t("shared.nav.cfp"), path: agenda_path, visible: current_site.open?(:agenda) && current_site.calls_for_submissions?(:agenda) },
      { name: t("shared.nav.agenda"), path: agenda_path, visible: current_site.open?(:agenda) && !current_site.calls_for_submissions?(:agenda) },
      { name: t("shared.nav.sponsors"), path: sponsors_path, visible: current_site.open?(:sponsors) },
      { name: t("shared.nav.indie_spaces"), path: indie_spaces_path, visible: current_site.open?(:indie_spaces) },
      { name: t("shared.nav.night_market"), path: night_market_index_path, visible: current_site.open?(:night_market) },
      { name: t("shared.nav.code_of_conduct"), path: code_of_conduct_path }
    ]
  end

  def secondary_menu_items
    @secondary_menu_items ||= MenuItem.secondary.ordered.map do |item|
      { name: item.name, path: item.link, visible: item.visible? }
    end
  end
end
