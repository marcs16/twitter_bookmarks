# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SessionsController, type: :controller do
  describe 'DELETE #destroy' do
    it 'clears the session and redirects to the root page' do
      user = User.create!(
        email: 'user@example.com',
        password: 'Password123!',
        twitter_id: '123'
      )

      session[:user_id] = user.id

      delete :destroy

      expect(session[:user_id]).to be_nil
      expect(response).to redirect_to(root_path)
    end
  end
end
