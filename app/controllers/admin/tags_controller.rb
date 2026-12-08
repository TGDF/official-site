# frozen_string_literal: true

module Admin
  class TagsController < Admin::BaseController
    before_action :find_tag, except: %i[index new create]

    def index
      @tags = Tag.all
    end

    def new
      @tag = Tag.new
    end

    def edit; end

    def create
      Mobility.with_locale(I18n.default_locale) do
        @tag = Tag.new(tag_params)
        return redirect_to(admin_tags_path, notice: notice_for(@tag)) if @tag.save

        render :new, status: :unprocessable_content
      end
    end

    def update
      Mobility.with_locale(admin_current_resource_locale) do
        return redirect_to(admin_tags_path, notice: notice_for(@tag)) if @tag.update(tag_params)

        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @tag.destroy
      redirect_to admin_tags_path, notice: notice_for(@tag)
    end

    private

    def find_tag
      @tag = Tag.find(params[:id])
    end

    def tag_params
      params.require(:tag).permit(:name)
    end
  end
end
