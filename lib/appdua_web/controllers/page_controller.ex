defmodule AppduaWeb.PageController do
  use AppduaWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
