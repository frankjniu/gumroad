# frozen_string_literal: true

require "spec_helper"

describe "config/initializers/mailer.rb" do
  let(:mail_config) { Rails.application.config.action_mailer }

  around do |example|
    saved = mail_config.dup
    example.run
  ensure
    mail_config.replace(saved)
  end

  # Loading the file again redefines its constants. rspec puts the stubbed ones back afterwards.
  def load_initializer(env:, branch_deployment:)
    %w[
      FOLLOWER_CONFIRMATION_MAIL_DOMAIN
      CREATOR_CONTACTING_CUSTOMERS_MAIL_DOMAIN
      CUSTOMERS_MAIL_DOMAIN
      SENDGRID_SMTP_ADDRESS
      RESEND_SMTP_ADDRESS
      EMAIL_CREDENTIALS
      SendGridApiResponseError
      ResendApiResponseError
    ].each { |name| stub_const(name, name.constantize) }
    stub_const("ENV", ENV.to_h.merge("BRANCH_DEPLOYMENT" => branch_deployment))
    allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new(env))
    silence_warnings { load Rails.root.join("config", "initializers", "mailer.rb") }
  end

  it "sends no mail from preview apps" do
    load_initializer(env: "staging", branch_deployment: "true")

    expect(mail_config.perform_deliveries).to be(false)
  end

  it "sends mail from shared staging" do
    load_initializer(env: "staging", branch_deployment: nil)

    expect(mail_config.perform_deliveries).not_to be(false)
  end

  it "sends mail from production" do
    load_initializer(env: "production", branch_deployment: "true")

    expect(mail_config.perform_deliveries).not_to be(false)
  end
end
