defmodule PhxSudokuWeb.PageController do
  use PhxSudokuWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
