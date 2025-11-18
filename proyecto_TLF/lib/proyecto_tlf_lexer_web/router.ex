defmodule ProyectoTlfLexerWeb.Router do
  use Plug.Router

  plug Plug.Static, at: "/", from: :proyecto_tlf_lexer, gzip: false, only: ~w(index.html)
  plug :match
  plug Plug.Parsers, parsers: [:urlencoded, :multipart, :json], pass: ["*/*"], json_decoder: Jason
  plug :dispatch

  get "/" do
    conn
    |> put_resp_content_type("text/html")
    |> send_file(200, Path.join(:code.priv_dir(:proyecto_tlf_lexer), "static/index.html"))
  end

  post "/analyze" do
    text = conn.body_params["text"] || ""

    try do
      %{tokens: tokens, errors: errors} = ProyectoTlfLexer.Lexer.tokenize(text)

      # Convertir errores de tuplas a mapas
      formatted_errors = Enum.map(errors, fn
        {:unrecognized, char, line, col} ->
          %{type: "unrecognized", value: char, line: line, col: col}
        {:unclosed_string, str, line, col} ->
          %{type: "unclosed_string", value: str, line: line, col: col}
        {:unclosed_block_comment, str, line, col} ->
          %{type: "unclosed_block_comment", value: str, line: line, col: col}
        {:unclosed_comment, str, line, col} ->
          %{type: "unclosed_block_comment", value: str, line: line, col: col}
        {:long_identifier, str, line, col} ->
          %{type: "long_identifier", value: str, line: line, col: col}
        error -> error
      end)

      conn
      |> put_resp_content_type("application/json")
      |> send_resp(200, Jason.encode!(%{tokens: tokens, errors: formatted_errors}))
    rescue
      e ->
        IO.inspect(e, label: "Error inesperado")
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(500, Jason.encode!(%{error: "Error interno del servidor: #{inspect(e)}"}))
    end
  end

  match _ do
    send_resp(conn, 404, "Not found")
  end
end
