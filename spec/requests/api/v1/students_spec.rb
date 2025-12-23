require 'rails_helper'

RSpec.describe "Api::V1::StudentsController", type: :request do
  let!(:school_admin) { User.create!(name: "Admin", email: "admin@test.com", password: "password", role: :school_admin) }
  let!(:school) { School.create!(name: "Test School", school_admin: school_admin) }
  let!(:course) { Course.create!(name: "Math", school: school) }
  let!(:batch) { Batch.create!(name: "Batch 1", course: course) }

  let!(:student) { User.create!(name: "Student", email: "student@test.com", password: "password", role: :student, school: school) }
  let!(:other_student) { User.create!(name: "Other Student", email: "other@student.com", password: "password", role: :student, school: school) }

  # Helper to create JWT headers for a user
  def auth_headers(user)
    token = JsonWebToken.encode(user_id: user.id)
    {
      'Authorization' => "Bearer #{token}",
      'Content-Type' => 'application/json'
    }
  end

  describe "POST #student_requests_enrollment" do
    it "creates a pending enrollment for the student" do
      expect {
        post "/api/v1/students/student_requests_enrollment",
             params: { batch_id: batch.id }.to_json,
             headers: auth_headers(student)
      }.to change(Enrollment, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["enrollment"]["status"]).to eq("pending")
      expect(json["enrollment"]["student_id"]).to eq(student.id)
    end

    it "does not allow duplicate enrollment" do
      Enrollment.create!(student: student, batch: batch, status: "pending")

      post "/api/v1/students/student_requests_enrollment",
           params: { batch_id: batch.id }.to_json,
           headers: auth_headers(student)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["errors"]).to include("Student already enrolled in this batch")
    end
  end

  describe "GET #batch_list" do
    it "returns courses and batches for the student's school" do
      get "/api/v1/students/batch_list", headers: auth_headers(student)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["success"]).to eq(true)
      expect(json["school_name"]).to eq(school.name)
      expect(json["courses"].first["name"]).to eq(course.name)
      expect(json["courses"].first["batches"].first["name"]).to eq(batch.name)
    end

    it "returns error if student has no school" do
      student.update(school: nil)
      get "/api/v1/students/batch_list", headers: auth_headers(student)
      json = JSON.parse(response.body)
      expect(json["success"]).to eq(false)
      expect(json["message"]).to eq("Student is not assigned to a school")
    end

  end

  describe "GET #classmates_list" do
    before do
      Enrollment.create!(student: student, batch: batch, status: :approved)
      Enrollment.create!(student: other_student, batch: batch, status: :approved)
    end

    it "returns classmates excluding current student" do
      get "/api/v1/students/classmates_list", headers: auth_headers(student)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
      expect(json.first["id"]).to eq(other_student.id)
      expect(json.first["batch_name"]).to eq(batch.name)
    end
  end
end
