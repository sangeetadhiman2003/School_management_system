class School < ApplicationRecord
  belongs_to :school_admin, class_name: 'User'
  has_many :courses
  validates :name, presence: true
end
