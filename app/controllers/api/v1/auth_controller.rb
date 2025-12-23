class Api::V1::AuthController < ApplicationController
  skip_before_action :authenticate_user!, only: [:login, :reset_password]

  # POST api/v1/signin
  def login
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      render json: { success: true, token: token, user: user }, status: :ok
    else
      render json: { success: false, error: 'Invalid email or password' }, status: :unauthorized
    end
  end

  # DELETE api/v1/signout
  def logout
    token = request.headers['Authorization']&.split(' ')&.last
    decoded = JsonWebToken.decode(token)
    if token && decoded
      BlacklistedToken.create!(token: token, exp: Time.at(decoded[:exp]))
      render json: { message: 'Logged out successfully' }
    else
      render json: { error: 'Invalid token' }, status: :unauthorized
    end
  end

  # POST api/v1/reset_password
  def reset_password
    user = User.find_by(email: params[:email])
    if user
      user.password = params[:password]
      user.password_confirmation = params[:password_confirmation]
      if user.save
        render json: { success: true, message: 'Password updated successfully' }
      else
        render json: { success: false, errors: user.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Email not found' }, status: :not_found
    end
  end

  private

  def authorize_request
    header = request.headers['Authorization']
    header = header.split(' ').last if header
    decoded = JsonWebToken.decode(header)
    @current_user = User.find_by(id: decoded[:user_id]) if decoded
    render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
  end
end
