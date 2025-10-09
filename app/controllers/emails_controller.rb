class EmailsController < ApplicationController
  def new
  end

  def create
    uploaded_files = params[:email_files]

    if uploaded_files.blank?
      flash[:alert] = "Please select at least one file to upload"
      render :new and return
    end

    files_array = uploaded_files.is_a?(Array) ? uploaded_files : [ uploaded_files ]
    files_array = files_array.reject { |f| f.is_a?(String) && f.blank? }

    if files_array.empty?
      flash[:alert] = "Please select at least one file to upload"
      render :new and return
    end

    files_array.each_with_index do |file, index|
      temp_path = save_temp_file(file, index)

      # Em produção, processa direto para evitar custo de worker
      # Em desenvolvimento, usa background job (Sidekiq)
      if Rails.env.production?
        ProcessEmailJob.perform_now(temp_path)
      else
        ProcessEmailJob.perform_later(temp_path)
      end
    end

    file_count = files_array.size
    flash[:notice] = "#{file_count} email(s) uploaded successfully and queued for processing!"
    sleep(1)
    redirect_to customers_path
  end

  private

  def save_temp_file(uploaded_file, index = 0)
    temp_dir = Rails.root.join("tmp", "uploads")
    FileUtils.mkdir_p(temp_dir)

    timestamp = Time.current.to_i
    filename = "#{timestamp}_#{index.to_s.rjust(3, "0")}_#{uploaded_file.original_filename}"
    temp_path = temp_dir.join(filename)

    File.open(temp_path, "wb") { |f| f.write(uploaded_file.read) }

    temp_path.to_s
  end
end
