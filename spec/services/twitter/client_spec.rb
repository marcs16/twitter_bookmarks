# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Twitter::Client do
  let(:user) do
    User.new(
      twitter_id: '123',
      token: 'access-token',
      refresh_token: 'refresh-token',
      expires_at: 30.minutes.from_now
    )
  end

  it 'requests bookmarks once with the expected Twitter fields' do
    refresher = instance_double(Twitter::TokenRefresher)

    allow(Twitter::TokenRefresher).to receive(:new).with(user).and_return(refresher)
    allow(refresher).to receive(:refresh_if_needed!).and_return(user)

    response = instance_double(
      RestClient::Response,
      body: { data: [{ id: '1' }] }.to_json
    )

    expect(RestClient::Request).to receive(:execute).once do |params|
      expect(params[:method]).to eq(:get)
      expect(params[:url]).to include('/users/123/bookmarks?')
      expect(params[:url]).to include('context_annotations')
      expect(params[:url]).to include('created_at')
      expect(params[:headers][:authorization]).to eq('Bearer access-token')
      response
    end

    result = described_class.new(user).bookmarks

    expect(result[:data]).to eq([{ id: '1' }])
  end
end
