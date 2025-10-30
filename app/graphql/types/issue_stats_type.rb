module Types 
  class IssueStatsType < Types::BaseObject 
    field :total, Integer, null: false 
    field :open, Integer, null: false 
    field :in_progress, Integer, null: false 
    field :review, Integer, null: false 
    field :closed, Integer, null: false 
    field :urgent, Integer, null: false 
    field :high, Integer, null: false 
    field :medium, Integer, null: false 
    field :low, Integer, null: false 
  end
end