# frozen_string_literal: true

# A scope marked strict_loading raises on a lazy load in development and test. Production only logs it, at debug
# level, so a page keeps serving; reporting it as a handled error keeps the missing preload visible in Sentry.
ActiveSupport::Notifications.subscribe("strict_loading_violation.active_record") do |event|
  owner, reflection = event.payload.values_at(:owner, :reflection)
  error = ActiveRecord::StrictLoadingViolationError.new(reflection.strict_loading_violation_message(owner))
  error.set_backtrace(caller)
  Rails.error.report(error, handled: true, severity: :warning)
end
