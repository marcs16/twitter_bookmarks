# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  describe '#stripe_data' do
    it 'returns user metadata used by Stripe' do
      user = described_class.new(id: 42, twitter_id: '123', nickname: 'luis')

      expect(user.stripe_data(nil)).to eq(
        metadata: {
          twitter_id: '123',
          user_id: 42,
          nickname: '@luis'
        }
      )
    end
  end
end
