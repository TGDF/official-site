# frozen_string_literal: true

# The copyright line at the foot of every front page.
class FooterComponent < ViewComponent::Base
  def call
    render(Ui::TextComponent.new(tone: :subtle, tag: :footer, class: "px-4 mt-12 mb-4 text-center")) do
      "Copyright © #{Date.current.year} All Rights Reserved. Powered by #{t('site_name')}."
    end
  end
end
