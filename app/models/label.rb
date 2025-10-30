class Label < ApplicationRecord
  has_many :issue_labels, dependent: :destroy 
  has_many :issues, through: :issue_labels 
  


  validates :name, presence: true, uniqueness: true, length: { minimum: 3, maximum: 50 }
  validates :color, presence: true, format: { with: /\A#[0-9A-Fa-f]{6}\z/ }

  # Scopes 
  scope :by_color, ->(color) { where(color: color) }
end
