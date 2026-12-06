# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  # What Amazon SES raises when a message cannot be sent: a rejection, no network, no credentials.
  DELIVERY_ERRORS = [ Aws::Errors::ServiceError, Seahorse::Client::NetworkingError, Aws::Errors::MissingCredentialsError ].freeze

  default from: Settings.mail.from
end
