module Types 
  class LabelType < Types::BaseObject 
    field :id, ID, null: false
    field :name, String, null: false 
    field :color, String, null: false 
    field :issue_count, Integer, null: false 
    
    
    def issue_count 
      object.issues.count 
    end
  end
end 