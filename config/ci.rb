# Run using bin/ci

CI.run do
  step "Setup", "bin/setup --skip-server"

  step "Style: Ruby", "bin/rubocop"
  step "Style: ERB design system", "pnpm exec herb-lint --no-github"
  step "Style: JavaScript design system", "pnpm exec eslint"
  step "Translations: missing keys", "bundle exec i18n-tasks missing"
  step "Translations: key order", "bundle exec i18n-tasks check-normalized"

  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: JavaScript package audit", "pnpm audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Tests: Minitest", "bin/rails test:all"

  # Optional: set a green GitHub commit status to unblock PR merge.
  # Requires the `gh` CLI and `gh extension install basecamp/gh-signoff`.
  # if success?
  #   step "Signoff: All systems go. Ready for merge and deploy.", "gh signoff"
  # else
  #   failure "Signoff: CI failed. Do not merge or deploy.", "Fix the issues and try again."
  # end
end
