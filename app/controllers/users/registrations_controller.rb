class Users::RegistrationsController < Devise::RegistrationsController
  def edit
    redirect_to account_profile_path
  end

  # Удаление аккаунта только после проверки пароля в кабинете.
  def destroy
    redirect_to account_profile_path, status: :see_other
  end

  protected

  def after_sign_up_path_for(user)
    after_sign_in_path_for(user)
  end

  def build_resource(attributes = {})
    super
    resource.registering = true
  end
end
