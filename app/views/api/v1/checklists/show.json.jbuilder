json.category @category.name
json.blocks @blocks do |block|
  json.extract! block, :code, :title, :hint, :why_it_matters, :question, :level
end
