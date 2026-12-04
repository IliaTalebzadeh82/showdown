class StatsController < ApplicationController
  def index
    @stats = TeamStats.new(Estimate.order(:created_at))
  end
end
