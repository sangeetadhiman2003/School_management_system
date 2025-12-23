require 'rails_helper'

RSpec.describe "Api::V1::Batches", type: :request do
  # Create a school admin first
  let!(:school_admin_user) { User.create!(email: "admin_#{SecureRandom.hex(4)}@example.com", password: 'password', role: 'school_admin') }

  # Create school with the required school_admin association
  let!(:school) { School.create!(name: 'Sunrise School', school_admin: school_admin_user) }

  # Course under the school
  let!(:course) { Course.create!(name: 'B.Com', school: school) }

  # Batch
  let!(:batch) { Batch.create!(name: 'First Batch', course: course) }

  # Student
  let!(:student) { User.create!(email: "student_#{SecureRandom.hex(4)}@example.com", password: 'password', role: 'student') }

  # Enrollment
  before do
    Enrollment.create!(student: student, batch: batch)
  end

  # JWT helper
  def auth_headers(user)
    token = JsonWebToken.encode(user_id: user.id)
    { 'Authorization' => "Bearer #{token}" }
  end

  describe "GET /api/v1/batches" do
    it "returns all batches" do
      get '/api/v1/batches', headers: auth_headers(school_admin_user)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['batches']).to be_an(Array)
      first_batch = json['batches'].first
      expect(first_batch['id']).to eq(batch.id)
      expect(first_batch['name']).to eq(batch.name)
      expect(first_batch['course_name']).to eq(course.name)
      expect(first_batch['school_name']).to eq(school.name)
    end
  end

  describe "POST /api/v1/batches" do
    it "creates a new batch with valid params" do
      post '/api/v1/batches',
           params: { batch: { name: 'Second Batch' }, course_id: course.id },
           headers: auth_headers(school_admin_user),
           as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['batch']['name']).to eq('Second Batch')
      expect(json['batch']['course_name']).to eq(course.name)
      expect(json['batch']['school_name']).to eq(school.name)
    end

    it "fails with invalid params" do
      post '/api/v1/batches',
           params: { batch: { name: '' }, course_id: course.id },
           headers: auth_headers(school_admin_user),
           as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['success']).to be false
      expect(json['errors']).to include("Name can't be blank")
    end
  end

  describe "GET /api/v1/batches/:id" do
    it "returns the batch" do
      get "/api/v1/batches/#{batch.id}", headers: auth_headers(school_admin_user)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['batch']['id']).to eq(batch.id)
      expect(json['batch']['name']).to eq(batch.name)
      expect(json['batch']['course_name']).to eq(course.name)
      expect(json['batch']['school_name']).to eq(school.name)
    end
  end

  describe "PATCH /api/v1/batches/:id" do
    it "updates the batch" do
      patch "/api/v1/batches/#{batch.id}",
            params: { batch: { name: 'Updated Batch' } },
            headers: auth_headers(school_admin_user),
            as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['batch']['name']).to eq('Updated Batch')
    end
  end

  describe "DELETE /api/v1/batches/:id" do
    it "deletes the batch" do
      batch.enrollments.destroy_all
      delete "/api/v1/batches/#{batch.id}", headers: auth_headers(school_admin_user)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['message']).to eq("Deleted Successfully")
      expect(Batch.exists?(batch.id)).to be false
    end
  end

  describe "GET /api/v1/batches/:id/show_student_list" do
    it "returns the list of students for the batch" do
      get "/api/v1/batches/#{batch.id}/show_student_list", headers: auth_headers(school_admin_user)
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json['classmates']).to be_an(Array)
      expect(json['classmates'].first['email']).to eq(student.email)
    end
  end
end
