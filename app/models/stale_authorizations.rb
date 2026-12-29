# frozen_string_literal: true

# The codes and tokens no agent can use any more. They stay a day, so that Doorkeeper still recognises
# one that is used a second time.
module StaleAuthorizations
  KEPT_FOR = 1.day

  def self.delete
    Doorkeeper::AccessGrant.where(created_at: ...KEPT_FOR.ago).delete_all
    Doorkeeper::AccessToken.where(revoked_at: ...KEPT_FOR.ago).delete_all
  end
end
