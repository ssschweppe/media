# Разовая правка уже залитых примеров: убирает «·» как разделитель из лида и текста.
# «650 тыс. ₽ · после сокращения — 410 тыс. ₽ · −37 %» → «650 тыс. ₽, после сокращения: 410 тыс. ₽ (−37 %)».
# Запуск: ruby bin/rails runner db/seeds/drop_dots.rb
fix = lambda do |text|
  next text if text.blank?

  text
    .gsub(/ · ([^·—\n]+?) — ([^·\n]+?) · ([^.\n]+)/) { ", #{$1}: #{$2} (#{$3})" }
    .gsub(/ · ([^·—\n]+?) — /) { ", #{$1}: " }
    .gsub(/\s+·\s+/, ", ")
end

Post.where("lead LIKE :dot OR body LIKE :dot", dot: "%·%").find_each do |post|
  post.update!(lead: fix.(post.lead), body: fix.(post.body))
  puts post.slug
end
