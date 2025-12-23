require 'rails_helper'

RSpec.describe School, type: :model do
  let!(:school_admin) do
    User.create!( name: "School Admin", role: "school_admin", email: "school_admin_#{SecureRandom.hex(4)}@example.com", password: "password123" )
  end

  describe "associations" do
    it "belongs to a school_admin" do
      school = School.create!(name: "Test School", school_admin: school_admin)
      expect(school.school_admin).to eq(school_admin)
    end

    it "has many courses" do
      school = School.create!(name: "Test School", school_admin: school_admin)
      course1 = Course.create!(name: "Math", school: school)
      course2 = Course.create!(name: "Science", school: school)
      expect(school.courses).to include(course1, course2)
    end
  end

  describe "validations" do
    it "is valid with a name and school_admin" do
      school = School.new(name: "Test School", school_admin: school_admin)
      expect(school).to be_valid
    end

    it "is invalid without a name" do
      school = School.new(name: nil, school_admin: school_admin)
      expect(school).not_to be_valid
      expect(school.errors[:name]).to include("can't be blank")
    end

    it "is invalid without a school_admin" do
      school = School.new(name: "Test School", school_admin: nil)
      expect(school).not_to be_valid
      expect(school.errors[:school_admin]).to include("must exist")
    end
  end
end
