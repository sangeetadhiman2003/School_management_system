require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it 'has many schools' do
      assoc = User.reflect_on_association(:schools)
      expect(assoc.macro).to eq(:has_many)
      expect(assoc.options[:foreign_key]).to eq(:school_admin_id)
    end

    it 'belongs to a school optionally' do
      assoc = User.reflect_on_association(:school)
      expect(assoc.macro).to eq(:belongs_to)
      expect(assoc.options[:optional]).to eq(true)
    end

    it 'has many enrollments' do
      assoc = User.reflect_on_association(:enrollments)
      expect(assoc.macro).to eq(:has_many)
      expect(assoc.options[:foreign_key]).to eq(:student_id)
    end

    it 'has many batches through enrollments' do
      assoc = User.reflect_on_association(:batches)
      expect(assoc.macro).to eq(:has_many)
      expect(assoc.options[:through]).to eq(:enrollments)
    end
  end

  describe 'validations' do
    it 'validates presence of email' do
      user = User.new(email: nil, password: 'password123', role: :student)
      expect(user.valid?).to be false
      expect(user.errors[:email]).to include("can't be blank")
    end

    it 'validates uniqueness of email' do
      # Add role here to satisfy NOT NULL constraint
      User.create!(email: 'test@example.com', password: 'password123', role: :student)
      user = User.new(email: 'test@example.com', password: 'password123', role: :student)
      expect(user.valid?).to be false
      expect(user.errors[:email]).to include("has already been taken")
    end
  end

  describe 'enums' do
    it 'defines role enum correctly' do
      expect(User.roles.keys).to contain_exactly('admin', 'school_admin', 'student')
    end

    it 'can set and query role' do
      user = User.new(email: "role_test@example.com", password: "password123", role: :student)
      expect(user.student?).to be true

      user.role = 'school_admin'
      expect(user.school_admin?).to be true
    end
  end

  describe 'password' do
    it 'requires a password when creating a new user' do
      user = User.new(email: "pass_test@example.com", role: :student)
      expect(user.valid?).to be false
      expect(user.errors[:password]).to include("can't be blank")
    end

    it 'hashes the password using has_secure_password' do
      user = User.create!(email: "secure_test@example.com", password: "password123", role: :student)
      expect(user.password_digest).to be_present
      expect(user.authenticate("password123")).to eq(user)
    end
  end
end
