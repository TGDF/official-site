# frozen_string_literal: true

# Copies rows another year published into the current site, so a returning speaker or
# sponsor is not typed again. A copy keeps every locale, its rich text and its order, and
# attaches the source's images: a blob is purged only once no year holds it.
module CopiesFromSite
  extend ActiveSupport::Concern

  class_methods do
    # The rows of +site+ with +ids+, copied into the current site with +attributes+ set.
    # One invalid copy raises ActiveRecord::RecordInvalid and saves none of them.
    def copy_from(site, ids, **attributes)
      sources = ActsAsTenant.with_tenant(site) { where(id: ids).to_a }
      transaction { sources.map { |source| source.copy(**attributes).tap(&:save!) } }
    end
  end

  def copy(**attributes)
    dup.tap do |copy|
      copy.assign_attributes(site: ActsAsTenant.current_tenant, **attributes)
      attachment_reflections.each_key { |name| copy.public_send(name).attach(public_send(name).blob) }
    end
  end
end
