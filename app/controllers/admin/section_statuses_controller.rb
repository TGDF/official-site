# frozen_string_literal: true

module Admin
  # What the public sees of each section of the year (Site::SECTION_STATUSES).
  class SectionStatusesController < OptionsController
    helper_method :section_contents

    self.options = Site::SECTION_STATUSES.keys.map { |section| :"#{section}_status" }

    private

    # What each section already holds, so an administrator sees what opening it shows.
    def section_contents
      { home: Slider.home, agenda: Session.all, speakers: Speaker.all, indie_spaces: ::IndieSpace::Game.all,
        night_market: ::NightMarket::Game.all, news: News.published, sponsors: Sponsor.all, tickets: Plan.all }
        .transform_values(&:count)
    end
  end
end
