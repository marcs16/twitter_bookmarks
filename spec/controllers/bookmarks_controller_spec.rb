# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookmarksController, type: :controller do
  let(:user) do
    User.create!(
      email: 'user@example.com',
      password: 'Password123!',
      twitter_id: '123',
      token: 'access-token',
      refresh_token: 'refresh-token',
      expires_at: 30.minutes.from_now
    )
  end

  let(:payment_processor) { instance_double('PaymentProcessor') }

  before do
    session[:user_id] = user.id
    allow_any_instance_of(User).to receive(:payment_processor).and_return(payment_processor)
  end

  describe 'GET #index' do
    it 'redirects unsubscribed users to checkout' do
      allow(payment_processor).to receive(:subscribed?).and_return(false)

      get :index

      expect(response).to redirect_to('/checkout')
    end

    it 'loads bookmarks with a single external client call for subscribed users' do
      allow(payment_processor).to receive(:subscribed?).and_return(true)

      client = instance_double(Twitter::Client)
      allow(Twitter::Client).to receive(:new).with(instance_of(User)).and_return(client)

      expect(client).to receive(:bookmarks).once.and_return(
        data: [
          {
            id: '1',
            context_annotations: [
              {
                domain: { id: '10' },
                entity: { id: '20', name: 'Ruby' }
              }
            ]
          }
        ],
        includes: {
          users: [
            { id: '99', name: 'Author' }
          ]
        }
      )

      get :index

      expect(response).to have_http_status(:ok)
    end
  end
end
