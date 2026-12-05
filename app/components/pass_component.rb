# frozen_string_literal: true

class PassComponent < ViewComponent::Base
  include LooksHelper

  with_collection_parameter :plan

  def initialize(plan:, site:)
    super()
    @plan = plan
    @site = site
  end

  def early_bird?
    return false if @site.ticket_early_bird_due_to.blank?

    @site.ticket_early_bird_due_to > Time.zone.now
  end

  def name
    return t("ticket.type.#{@plan}") unless early_bird?

    "#{t("ticket.type.#{@plan}")} (#{t('ticket.early_bird')})"
  end

  def current_price
    return early_price if early_bird?

    price
  end

  def price
    @site.send(:"ticket_#{@plan}_price").to_i
  end

  def early_price
    @site.send(:"ticket_early_#{@plan}_price").to_i
  end

  # Extra lines a plan lists under ticket.info.<plan>.others; a plan may list none.
  def informations
    key = "ticket.info.#{@plan}.others"
    I18n.exists?(key) ? Array(t(key)) : []
  end
end
