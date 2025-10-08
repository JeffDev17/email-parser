class EmailsController < ApplicationController
  def new
  end

  def create
    uploaded_file = params[:email_file]

    if uploaded_file.blank?
      flash[:alert] = "Please select a file to upload"
      render :new and return
    end

    temp_path = save_temp_file(uploaded_file)
    ProcessEmailJob.perform_later(temp_path)

    sleep(1)

    flash[:notice] = "Email uploaded successfully!"
    redirect_to customers_path
  end

  private

  def save_temp_file(uploaded_file)
    temp_dir = Rails.root.join("tmp", "uploads")
    FileUtils.mkdir_p(temp_dir)

    temp_path = temp_dir.join("#{Time.current.to_i}_#{uploaded_file.original_filename}")
    File.open(temp_path, "wb") { |f| f.write(uploaded_file.read) }

    temp_path.to_s
  end
end
