defmodule Appdua.Repo do
  use Ecto.Repo,
    otp_app: :appdua,
    adapter: Ecto.Adapters.Postgres
end
