# frozen_string_literal: true

# The copyright line at the foot of every front page. The layout places it with a margin.
class FooterComponent < ViewComponent::Base
  def initialize(**html)
    super()
    @html = html
  end

  def call
    render(Ui::TextComponent.new(tone: :subtle, tag: :footer, **@html, class: class_names("px-4 text-center", @html[:class]))) do
      "Copyright © #{Date.current.year} All Rights Reserved. Powered by #{t('site_name')}."
    end
  end
end
