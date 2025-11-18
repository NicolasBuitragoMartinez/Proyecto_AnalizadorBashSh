defmodule ProyectoTlfLexer.Application do
  @moduledoc false
  use Application

  def start(_type, _args) do
    port = Application.get_env(:proyecto_tlf_lexer, ProyectoTlfLexerWeb)[:port] || 4000

    children = [
      {Plug.Cowboy, scheme: :http, plug: ProyectoTlfLexerWeb.Router, options: [port: port]}
    ]

    opts = [strategy: :one_for_one, name: ProyectoTlfLexer.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
