# frozen_string_literal: true

# @display theme front
class LanguageSwitchButtonComponentPreview < ViewComponent::Preview
  def default
    render(LanguageSwitchButtonComponent.new(current_locale: :"zh-TW"))
  end
end
