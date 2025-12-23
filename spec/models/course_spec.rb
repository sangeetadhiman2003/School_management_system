require 'rails_helper'

RSpec.describe Course, type: :model do
  let(:school_admin) { User.create!(email: 'school_admin@example.com', password: 'password', password_confirmation: 'password', role: :school_admin) }
  let(:school) { School.create!(name: 'Test School', school_admin: school_admin) }

  describe 'validations' do
    it 'is valid with a name and school' do
      course = Course.new(name: 'Math', school: school)
      expect(course).to be_valid
    end

    it 'is invalid without a name' do
      course = Course.new(school: school)
      expect(course.valid?).to be false
      expect(course.errors[:name]).to include("can't be blank")
    end
  end

  describe 'associations' do
    it 'belongs to a school' do
      assoc = Course.reflect_on_association(:school)
      expect(assoc.macro).to eq(:belongs_to)
    end

    it 'has many batches' do
      assoc = Course.reflect_on_association(:batches)
      expect(assoc.macro).to eq(:has_many)
    end
  end
end
