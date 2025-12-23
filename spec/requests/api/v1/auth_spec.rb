require 'rails_helper'

RSpec.describe Api::V1::AuthController, type: :controller do
  # Add role: :student to fix NOT NULL constraint error
  let!(:user) { User.create!(email: 'test@example.com', password: 'password', password_confirmation: 'password', role: :student) }
  let(:valid_credentials) { { email: user.email, password: 'password' } }
  let(:invalid_credentials) { { email: user.email, password: 'wrongpassword' } }

  describe 'POST #login' do
    context 'with valid credentials' do
      it 'returns a token and user' do
        post :login, params: valid_credentials
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['success']).to be true
        expect(json['token']).not_to be_nil
        expect(json['user']['email']).to eq(user.email)
      end
    end

    context 'with invalid credentials' do
      it 'returns unauthorized' do
        post :login, params: invalid_credentials
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json['success']).to be false
        expect(json['error']).to eq('Invalid email or password')
      end
    end
  end

  describe 'DELETE #logout' do
    it 'blacklists the token' do
      token = JsonWebToken.encode(user_id: user.id)
      request.headers['Authorization'] = "Bearer #{token}"
      delete :logout
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Logged out successfully')
      expect(BlacklistedToken.exists?(token: token)).to be true
    end
  end

  describe 'POST #reset_password' do
    context 'when email exists' do
      it 'updates the password' do
        post :reset_password, params: { email: user.email, password: 'newpassword', password_confirmation: 'newpassword' }
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['success']).to be true
        expect(json['message']).to eq('Password updated successfully')
      end
    end

    context 'when email does not exist' do
      it 'returns not found' do
        post :reset_password, params: { email: 'wrong@example.com', password: '123456', password_confirmation: '123456' }
        expect(response).to have_http_status(:not_found)
        json = JSON.parse(response.body)
        expect(json['error']).to eq('Email not found')
      end
    end
  end
end
