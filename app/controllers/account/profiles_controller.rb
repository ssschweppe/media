class Account::ProfilesController < Account::BaseController
  before_action :load_profile

  def show
  end

  def update
    @editing = params.expect(:field)
    case @editing
    when "newsletter"
      if params[:subscribe] == "1"
        Subscriber.find_or_create_by!(email: current_user.email) { |item| item.consent = "1" }
      else
        @subscriber&.destroy!
      end
    when "nickname"
      return invalid unless current_user.update(params.require(:user).permit(:nickname))
    when "email", "password"
      attributes = params.require(:user).permit(@editing, :current_password)
      if attributes[@editing].blank?
        current_user.errors.add(@editing, :blank)
        return invalid
      end
      return invalid unless current_user.update_with_password(attributes)

      bypass_sign_in(current_user)
    when "sessions"
      # Devise связывает сессии с солью пароля. Повторное хеширование отзывает старые сессии.
      return invalid unless check_password

      current_user.update!(password: params[:current_password])
      sign_out(current_user)
      return redirect_to new_user_session_path, status: :see_other
    else
      raise ActiveRecord::RecordNotFound
    end
    redirect_to account_profile_path, status: :see_other
  end

  def destroy
    @editing = "delete"
    return invalid unless check_password

    user = current_user
    user.destroy!
    sign_out(:user)
    redirect_to root_path, status: :see_other, notice: "Аккаунт удалён"
  end

  private

  def check_password
    return true if current_user.valid_password?(params[:current_password].to_s)

    current_user.errors.add(:current_password, "Неверный пароль")
    false
  end

  def load_profile
    @subscriber = Subscriber.find_by(email: current_user.email)
    @editing = params[:edit]
  end

  def invalid
    render :show, status: :unprocessable_content
  end
end
