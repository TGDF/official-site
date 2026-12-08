# frozen_string_literal: true

module Admin
  class SlidersController < Admin::BaseController
    before_action :find_slider, except: %i[index new create]

    def index
      @sliders = Slider.with_attached_image
    end

    def new
      @slider = Slider.new
    end

    def edit; end

    def create
      @slider = Slider.new(permitted_params)
      return redirect_to(admin_sliders_path, notice: notice_for(@slider)) if @slider.save

      render :new, status: :unprocessable_content
    end

    def update
      return redirect_to(admin_sliders_path, notice: notice_for(@slider)) if @slider.update(permitted_params)

      render :edit, status: :unprocessable_content
    end

    def destroy
      @slider.destroy
      redirect_to admin_sliders_path, notice: notice_for(@slider)
    end

    private

    def permitted_params
      params
        .require(:slider)
        .permit(:image, :remove_image, :language, :page, :interval)
    end

    def find_slider
      @slider = Slider.find(params[:id])
    end
  end
end
