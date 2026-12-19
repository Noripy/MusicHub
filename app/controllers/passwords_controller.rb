class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[ edit update ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_password_path, alert: "Try again later." }

  def new
  end

  def create
    if user = User.find_by(email_address: params[:email_address])
      PasswordsMailer.reset(user).deliver_later
    end

    redirect_to new_session_path, notice: "パスワード再設定の案内を送信しました（該当のメールアドレスが登録されている場合）。"
  end

  def edit
  end

  def update
    # has_secure_password は空文字のパスワードを「変更なし」として無視するため、
    # 空のまま送られると何も変わらないのに成功扱いになり、全セッションも破棄されてしまう。
    if params[:password].blank?
      return redirect_to edit_password_path(params[:token]), alert: "新しいパスワードを入力してください。"
    end

    if @user.update(params.permit(:password, :password_confirmation))
      @user.sessions.destroy_all
      redirect_to new_session_path, notice: "パスワードを再設定しました。"
    else
      redirect_to edit_password_path(params[:token]), alert: @user.errors.full_messages.to_sentence
    end
  end

  private
    def set_user_by_token
      @user = User.find_by_password_reset_token!(params[:token])
    rescue ActiveSupport::MessageVerifier::InvalidSignature
      redirect_to new_password_path, alert: "パスワード再設定リンクが無効か、有効期限が切れています。"
    end
end
