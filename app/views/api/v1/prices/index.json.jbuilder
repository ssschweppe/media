json.min_sample PriceReport::MIN_SAMPLE
json.prices @summaries do |category, summary|
  json.category category.name
  json.slug category.slug
  json.merge! summary
end
