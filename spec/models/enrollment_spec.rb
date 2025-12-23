require 'rails_helper'
require 'securerandom'

RSpec.describe Enrollment, type: :model do
  let!(:student)       { User.create!(email: "student_#{SecureRandom.hex(4)}@example.com", password: 'password', role: 'student') }
  let!(:school_admin)  { User.create!(email: "admin_#{SecureRandom.hex(4)}@example.com", password: 'password', role: 'school_admin') }
  let!(:school)        { School.create!(name: 'Test School', school_admin: school_admin) }
  let!(:course)        { Course.create!(name: 'Math', school: school) }
  let!(:batch)         { Batch.create!(name: 'Batch 1', course: course) }

  describe 'associations' do
    it 'belongs to a student' do
      enrollment = Enrollment.create!(student: student, batch: batch, status: 'pending')
      expect(enrollment.student).to eq(student)
    end

    it 'belongs to a batch' do
      enrollment = Enrollment.create!(student: student, batch: batch, status: 'pending')
      expect(enrollment.batch).to eq(batch)
    end
  end

  describe 'validations' do
    it 'validates uniqueness of student per batch' do
      Enrollment.create!(student: student, batch: batch, status: 'pending')
      duplicate = Enrollment.new(student: student, batch: batch, status: 'pending')
      expect(duplicate.valid?).to be false
      expect(duplicate.errors[:student_id]).to include("already enrolled in this batch")
    end
  end

  describe 'enum status' do
    it 'allows valid statuses' do
      enrollment = Enrollment.create!(student: student, batch: batch, status: 'pending')
      expect(enrollment.status).to eq('pending')

      enrollment.update(status: 'approved')
      expect(enrollment.status).to eq('approved')

      enrollment.update(status: 'denied')
      expect(enrollment.status).to eq('denied')
    end
  end
end
