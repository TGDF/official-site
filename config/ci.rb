# Run using bin/ci

CI.run do
  step "Setup", "bin/setup --skip-server"

  step "Style: Ruby", "bin/rubocop"
  step "Translations: missing keys", "bundle exec i18n-tasks missing"

  step "Security: Gem audit", "bin/bundler-audit"
  # Yarn audit stays out while the swiper advisory is accepted: @stimulus-components/carousel
  # pins swiper ^11, so the step could only fail. Dependabot alerts keep tracking JS advisories.
  # step "Security: Yarn vulnerability audit", "yarn audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Tests: RSpec", "bundle exec rspec"
  step "Tests: Cucumber", "bundle exec cucumber"
  step "Tests: Minitest", "bin/rails test:all"

  # Optional: set a green GitHub commit status to unblock PR merge.
  # Requires the `gh` CLI and `gh extension install basecamp/gh-signoff`.
  # if success?
  #   step "Signoff: All systems go. Ready for merge and deploy.", "gh signoff"
  # else
  #   failure "Signoff: CI failed. Do not merge or deploy.", "Fix the issues and try again."
  # end
end
