defmodule ProyectoTlfLexer.LexerTest do
  use ExUnit.Case
  alias ProyectoTlfLexer.Lexer

  test "tokenize simple code" do
    input = "echo \"hola\"; # comentario\nvar1=123 45.67"
    res = Lexer.tokenize(input)
    assert is_map(res)
    assert Enum.any?(res.tokens, fn t -> t.category == "string" end)
    assert Enum.any?(res.tokens, fn t -> t.category in ["number_integer","number_decimal"] end)
  end

  test "unclosed string error" do
    input = "echo \"no cierre"
    res = Lexer.tokenize(input)
    assert Enum.any?(res.errors, fn e -> elem(e,0) == :unclosed_string end)
  end
end
