class Project < ApplicationRecord
  belongs_to :owner, class_name: 'User'
  has_many :project_members, dependent: :destroy
  has_many :members, through: :project_members, source: :user
  has_many :issues, dependent: :destroy 

  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, length: { maximum: 1000 }

  scope :owned_by, ->(user) { where(owner: user) }
  scope :accessible_by, ->(user) { 
    where(owner: user).or(joins(:project_members).where(project_members: { user: user }))
  }
end