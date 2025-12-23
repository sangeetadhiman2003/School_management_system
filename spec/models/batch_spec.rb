require 'rails_helper'

RSpec.describe Batch, type: :model do
  let(:user)   { User.create!(email: 'school_admin@example.com', password: 'password', password_confirmation: 'password', role: :school_admin) }
  let(:school) { School.create!(name: 'Test School', school_admin: user) }
  let(:course) { Course.create!(name: 'Math', school: school) }

  describe 'validations' do
    it 'is valid with a name and course' do
      batch = Batch.new(name: 'Batch 1', course: course)
      expect(batch).to be_valid
    end

    it 'is invalid without a name' do
      batch = Batch.new(course: course)
      expect(batch.valid?).to be false
      expect(batch.errors[:name]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'belongs to a course' do
      assoc = Batch.reflect_on_association(:course)
      expect(assoc.macro).to eq(:belongs_to)
    end

    it 'has many enrollments' do
      assoc = Batch.reflect_on_association(:enrollments)
      expect(assoc.macro).to eq(:has_many)
    end

    it 'has many students through enrollments' do
      assoc = Batch.reflect_on_association(:students)
      expect(assoc.macro).to eq(:has_many)
      expect(assoc.options[:through]).to eq(:enrollments)
      expect(assoc.options[:source]).to eq(:student)
    end
  end
end
