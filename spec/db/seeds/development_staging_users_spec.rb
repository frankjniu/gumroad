# frozen_string_literal: true

require "spec_helper"

describe "db/seeds/020_development_staging/01_users.rb" do
  def seed(env)
    allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new(env))
    load Rails.root.join("db", "seeds", "020_development_staging", "01_users.rb")
  end

  it "seeds no staff account with a known password outside development" do
    seed("staging")

    expect(User.find_by(email: "seller@gumroad.com").valid_password?("password")).to be(true)
    expect(User.is_team_member).to be_empty
    expect(User.find_by(email: ApplicationMailer::ADMIN_EMAIL).valid_password?("password")).to be(false)
  end

  it "makes the seller staff in development" do
    seed("development")

    expect(User.is_team_member.pluck(:email)).to eq(["seller@gumroad.com"])
  end
end
