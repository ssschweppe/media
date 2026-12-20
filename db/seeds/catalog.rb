# Отдельная загрузка каталога через bin/rails runner db/seeds/catalog.rb
require_relative "catalog_posts"

module CatalogSeeds
  extend CatalogPosts

  def self.seed
    ApplicationRecord.transaction do
      create_rubrics
      create_catalog_posts
    end
  end
end

CatalogSeeds.seed
