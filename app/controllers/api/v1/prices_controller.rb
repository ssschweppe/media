class Api::V1::PricesController < Api::V1::BaseController
  def index
    @summaries = Category.ordered.map { |category| [ category, PriceReport.summary_for(category) ] }
  end
end
