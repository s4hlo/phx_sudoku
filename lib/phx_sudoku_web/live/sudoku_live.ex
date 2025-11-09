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
     |> assign(:error, nil)}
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
     |> assign(:error, nil)}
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
    
    {:noreply,
     socket
     |> assign(:solving, true)
     |> assign(:error, nil)
     |> assign(:solved_grid, nil)}
     |> then(fn socket ->
       case PhxSudoku.Sudoku.solve(grid_list, socket.assigns.selected_algorithm) do
         nil ->
           assign(socket, 
             solving: false,
             error: "No solution found. Please check your input.",
             solved_grid: nil
           )
         
         solved ->
           assign(socket,
             solving: false,
             solved_grid: solved,
             error: nil
           )
       end
     end)
  end

  def handle_event("clear", _params, socket) do
    {:noreply,
     socket
     |> assign(:grid, create_empty_grid(@grid_size))
     |> assign(:solved_grid, nil)
     |> assign(:error, nil)}
  end

  defp create_empty_grid(size) do
    for _ <- 0..(size - 1) do
      for _ <- 0..(size - 1) do
        0
      end
    end
  end
end
