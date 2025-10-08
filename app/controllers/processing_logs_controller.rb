class ProcessingLogsController < ApplicationController
  def index
    @processing_logs = ProcessingLog.order(created_at: :desc)

    if params[:status].present?
      @processing_logs = @processing_logs.where(status: params[:status])
    end

    @processing_logs = @processing_logs.page(params[:page]).per(20)
  end
end
