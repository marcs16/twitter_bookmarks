# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Twitter::TokenRefresher do
  let(:user) do
    User.create!(
      email: 'user@example.com',
      password: 'Password123!',
      twitter_id: '123',
      token: 'old-token',
      refresh_token: 'refresh-token',
      expires_at: 1.minute.ago
    )
  end

  before do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with('TWITTER_CLIENT_ID').and_return('client-id')
    allow(ENV).to receive(:fetch).with('TWITTER_CLIENT_SECRET').and_return('client-secret')
  end

  it 'refreshes an expired access token' do
    response = instance_double(
      RestClient::Response,
      body: {
        access_token: 'new-token',
        refresh_token: 'new-refresh-token',
        expires_in: 7200
      }.to_json
    )

    expect(RestClient::Request).to receive(:execute).with(
      hash_including(
        method: :post,
        url: described_class::TOKEN_URL
      )
    ).and_return(response)

    described_class.new(user).refresh_if_needed!

    expect(user.reload.token).to eq('new-token')
    expect(user.refresh_token).to eq('new-refresh-token')
    expect(user.expires_at).to be > 1.hour.from_now
  end

  it 'does not refresh a valid token' do
    user.update!(expires_at: 30.minutes.from_now)

    expect(RestClient::Request).not_to receive(:execute)

    described_class.new(user).refresh_if_needed!
  end
end
