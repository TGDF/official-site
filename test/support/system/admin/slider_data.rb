# frozen_string_literal: true

module System
  module Admin
    module SliderData
      def create_home_slide(language)
        Slider.create!(image: fixture_file_upload("TGDF.png"), language:, interval: "5000", page: "home")
      end
    end
  end
end
