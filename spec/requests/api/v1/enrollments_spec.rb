require 'rails_helper'
require 'securerandom'

RSpec.describe "Api::V1::Enrollments", type: :request do
  let!(:student) { User.create!(email: "student_#{SecureRandom.hex(4)}@example.com", password: 'password', role: 'student') }
  let!(:school_admin) { User.create!(email: "admin_#{SecureRandom.hex(4)}@example.com", password: 'password', role: 'school_admin') }

  let!(:school) { School.create!(name: 'Test School', school_admin: school_admin) }

  let!(:course) { Course.create!(name: 'Math', school: school) }
  let!(:batch) { Batch.create!(name: 'Batch 1', course: course) }
  let!(:enrollment) { Enrollment.create!(student: student, batch: batch, status: 'pending') }

  def auth_headers(user)
    token = JsonWebToken.encode(user_id: user.id)
    { 'Authorization' => "Bearer #{token}" }
  end

  describe "PATCH /api/v1/enrollments/:id" do
    it "updates the enrollment status to approved" do
      patch "/api/v1/enrollments/#{enrollment.id}", params: { status: 'approved' }, headers: auth_headers(school_admin)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['enrollment']['request_status']).to eq('approved')
    end

    it "fails with invalid status" do
      patch "/api/v1/enrollments/#{enrollment.id}", params: { status: 'invalid' }, headers: auth_headers(school_admin)
      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['success']).to be false
      expect(json['errors']).to eq('Invalid status')
    end
  end

  describe "GET /api/v1/enrollments" do
    it "returns all enrollments for admin" do
      get "/api/v1/enrollments", headers: auth_headers(school_admin)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['enrollments'].length).to be >= 1
    end

    it "filters enrollments by status" do
      get "/api/v1/enrollments", params: { status: 'pending' }, headers: auth_headers(school_admin)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['enrollments'].all? { |e| e['request_status'] == 'pending' }).to be true
    end

    it "returns forbidden for student" do
      get "/api/v1/enrollments", headers: auth_headers(student)
      expect(response).to have_http_status(:forbidden)
      json = JSON.parse(response.body)
      expect(json['success']).to be false
      expect(json['error']).to eq('Unauthorized')
    end
  end
end
