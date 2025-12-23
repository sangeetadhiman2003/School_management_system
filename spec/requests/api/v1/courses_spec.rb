require 'rails_helper'
require 'securerandom'

RSpec.describe "Api::V1::Courses", type: :request do
  let!(:school_admin) do
    User.create!(
      email: "admin_#{SecureRandom.hex(4)}@example.com",
      password: 'password',
      password_confirmation: 'password',
      role: 'school_admin'
    )
  end

  let!(:school) do
    School.create!(name: 'Test School', school_admin: school_admin)
  end

  let!(:course) do
    Course.create!(name: 'Math', school: school)
  end

  def auth_headers(user)
    token = JsonWebToken.encode(user_id: user.id)
    {
      'Authorization' => "Bearer #{token}",
      'Content-Type' => 'application/json'
    }
  end

  describe "POST /api/v1/courses" do
    it "creates a new course with valid params" do
      post '/api/v1/courses',
           params: { course: { name: 'Science' }, school_id: school.id }.to_json,
           headers: auth_headers(school_admin)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['course']['name']).to eq('Science')
    end

    it "fails with invalid params" do
      post '/api/v1/courses',
           params: { course: { name: '' }, school_id: school.id }.to_json,
           headers: auth_headers(school_admin)

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['success']).to be false
      expect(json['errors']).to include("Name can't be blank")
    end
  end

  describe "GET /api/v1/courses/:id" do
    it "returns the course" do
      get "/api/v1/courses/#{course.id}", headers: auth_headers(school_admin)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['course']['name']).to eq(course.name)
    end
  end

  describe "PATCH /api/v1/courses/:id" do
    it "updates the course" do
      patch "/api/v1/courses/#{course.id}",
            params: { course: { name: 'Updated Math' } }.to_json,
            headers: auth_headers(school_admin)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['course']['name']).to eq('Updated Math')
    end
  end

  describe "DELETE /api/v1/courses/:id" do
    it "deletes the course" do
      delete "/api/v1/courses/#{course.id}", headers: auth_headers(school_admin)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['message']).to eq("Deleted Successfully")
      expect(Course.exists?(course.id)).to be false
    end
  end
end
