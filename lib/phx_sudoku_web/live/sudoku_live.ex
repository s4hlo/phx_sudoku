defmodule PhxSudokuWeb.SudokuLive do
  use PhxSudokuWeb, :live_view

  @grid_size 9
  @algorithms [
    {"Backtracking", PhxSudoku.Sudoku.Backtracking},
    {"Algorithm X", PhxSudoku.Sudoku.AlgorithmX}
  ]

  def mount(_params, _session, socket) do
    initial_grid = create_empty_grid(@grid_size)

    {:ok,
     socket
     |> assign(:grid_size, @grid_size)
     |> assign(:grid, initial_grid)
     |> assign(:solved_grid, nil)
     |> assign(:selected_algorithm, PhxSudoku.Sudoku.Backtracking)
     |> assign(:algorithms, @algorithms)
     |> assign(:solving, false)
     |> assign(:error, nil)
     |> assign(:debug_input, nil)
     |> assign(:debug_result, nil)}
  end

  def handle_event("update_cell", %{"row" => row_str, "col" => col_str, "value" => value}, socket) do
    row = String.to_integer(row_str)
    col = String.to_integer(col_str)

    new_value =
      case value do
        "" -> 0
        val when val in ["1", "2", "3", "4", "5", "6", "7", "8", "9"] -> String.to_integer(val)
        _ -> 0
      end

    new_grid =
      socket.assigns.grid
      |> List.update_at(row, fn row_list ->
        List.update_at(row_list, col, fn _ -> new_value end)
      end)

    {:noreply,
     socket
     |> assign(:grid, new_grid)
     |> assign(:solved_grid, nil)
     |> assign(:error, nil)
     |> assign(:debug_input, nil)
     |> assign(:debug_result, nil)}
  end

  def handle_event("select_algorithm", %{"algorithm" => algorithm_str}, socket) do
    algorithm =
      case algorithm_str do
        "PhxSudoku.Sudoku.Backtracking" -> PhxSudoku.Sudoku.Backtracking
        "PhxSudoku.Sudoku.AlgorithmX" -> PhxSudoku.Sudoku.AlgorithmX
        _ -> PhxSudoku.Sudoku.Backtracking
      end

    {:noreply, assign(socket, :selected_algorithm, algorithm)}
  end

  def handle_event("solve", _params, socket) do
    grid = socket.assigns.grid

    # Convert grid to list of lists of integers
    grid_list =
      Enum.map(grid, fn row ->
        Enum.map(row, fn
          "" -> 0
          val when is_binary(val) -> String.to_integer(val)
          val when is_integer(val) -> val
          _ -> 0
        end)
      end)

    grid_size = @grid_size
    box_size = PhxSudoku.Utils.calculate_box_size(grid_size)

    # Validate grid before attempting to solve
    unless PhxSudoku.Validator.valid_initial_grid?(grid_list, grid_size, box_size) do
      {:noreply,
       socket
       |> assign(:solving, false)
       |> assign(
         :error,
         "Sudoku inválido! Verifique se não há números duplicados na mesma linha, coluna ou caixa 3x3."
       )
       |> assign(:solved_grid, nil)
       |> assign(:debug_input, grid_list)
       |> assign(:debug_result, nil)
       |> assign(:debug_error, nil)}
    else
      socket =
        socket
        |> assign(:solving, true)
        |> assign(:error, nil)
        |> assign(:solved_grid, nil)
        |> assign(:debug_input, grid_list)
        |> assign(:debug_result, nil)
        |> assign(:debug_error, nil)

      try do
        result = PhxSudoku.Sudoku.solve(grid_list, socket.assigns.selected_algorithm)

        socket =
          case result do
            nil ->
              assign(socket,
                solving: false,
                error: "Nenhuma solução encontrada. Verifique se o sudoku está correto.",
                solved_grid: nil,
                debug_result: nil
              )

            solved ->
              assign(socket,
                solving: false,
                solved_grid: solved,
                error: nil,
                debug_result: solved
              )
          end

        {:noreply, socket}
      rescue
        e ->
          error_message = Exception.message(e)
          error_stack = Exception.format_stacktrace(__STACKTRACE__)

          {:noreply,
           socket
           |> assign(:solving, false)
           |> assign(:error, "Erro: #{error_message}")
           |> assign(:debug_result, nil)
           |> assign(:debug_error, "#{error_message}\n\nStacktrace:\n#{error_stack}")}
      end
    end
  end

  def handle_event("clear", _params, socket) do
    {:noreply,
     socket
     |> assign(:grid, create_empty_grid(@grid_size))
     |> assign(:solved_grid, nil)
     |> assign(:error, nil)
     |> assign(:debug_input, nil)
     |> assign(:debug_result, nil)
     |> assign(:debug_error, nil)}
  end

  defp create_empty_grid(size) do
    for _ <- 0..(size - 1) do
      for _ <- 0..(size - 1) do
        0
      end
    end
  end
end
