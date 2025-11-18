defmodule ProyectoTlfLexer.MixProject do
  use Mix.Project

  def project do
    [
      app: :proyecto_tlf_lexer,
      version: "1.0.0",
      elixir: "~> 1.12",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: releases()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {ProyectoTlfLexer.Application, []}
    ]
  end

  defp deps do
    [
      {:plug_cowboy, "~> 2.6"},
      {:jason, "~> 1.4"}
    ]
  end

  defp releases do
    [
      proyecto_tlf_lexer: [
        include_executables_for: [:unix, :windows],
        applications: [runtime_tools: :permanent],
        steps: [:assemble, :tar]
      ]
    ]
  end
end
