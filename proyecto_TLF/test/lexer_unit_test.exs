defmodule ProyectoTlfLexer.LexerUnitTest do
  use ExUnit.Case
  alias ProyectoTlfLexer.Lexer

  test "identificador largo genera error" do
    input = "this_identifier_is_definitely_way_too_long = 1"
    res = Lexer.tokenize(input)
    assert Enum.any?(res.errors, fn e -> elem(e,0) == :long_identifier end)
  end

  test "comentario de bloque sin cerrar" do
    input = "/* un comentario sin cerrar"
    res = Lexer.tokenize(input)
    assert Enum.any?(res.errors, fn e -> elem(e,0) == :unclosed_comment end)
  end

  test "operadores multi caracter y ++ --" do
    input = "a==b; c!=d; e>=f; g<=h; i++; j--;"
    res = Lexer.tokenize(input)
    lexemes = Enum.map(res.tokens, & &1.lexeme)
    assert "==" in lexemes
    assert "!=" in lexemes
    assert ">=" in lexemes
    assert "<=" in lexemes
    assert "++" in lexemes
    assert "--" in lexemes
  end

  test "formas de variables y subshell" do
    input = "echo $var ${var} $(cmd)"
    res = Lexer.tokenize(input)
    categories = Enum.map(res.tokens, & &1.category)
    assert Enum.any?(categories, fn c -> c == "variable" end)
    assert Enum.any?(Enum.map(res.tokens, & &1.lexeme), fn l -> String.starts_with?(l, "${") end)
    assert Enum.any?(Enum.map(res.tokens, & &1.lexeme), fn l -> String.starts_with?(l, "$(") end)
  end

  test "manejo de nuevas líneas y posición" do
    input = "line1\nline2\n\nline4"
    res = Lexer.tokenize(input)
    tokens = res.tokens
    # La entrada contiene 3 identificadores: line1, line2, line4
    assert length(tokens) == 3
    assert Enum.at(tokens, 0).line == 1
    assert Enum.at(tokens, 1).line == 2
    assert Enum.at(tokens, 2).line == 4
  end

  test "strings con caracteres de escape" do
    input = ~s("texto con \\"comillas\\" escapadas" 'texto con \\'comillas\\' simples')
    res = Lexer.tokenize(input)
    assert length(res.errors) == 0
    strings = Enum.filter(res.tokens, & &1.category == "string")
    assert length(strings) == 2
  end

  test "comentarios de línea y bloque" do
    input = """
    # comentario de línea
    /* comentario
       de bloque */
    codigo /* otro */ aqui
    """
    res = Lexer.tokenize(input)
    comments = Enum.filter(res.tokens, & &1.category in ["comment_line", "comment_block"])
    assert length(comments) == 3
  end

  test "operadores lógicos y aritméticos" do
    input = "a && b || !c + d * (e - f) / g % h"
    res = Lexer.tokenize(input)
    ops = Enum.filter(res.tokens, & String.starts_with?(&1.category, "op_"))
    assert length(ops) >= 8
  end

  test "cadena sin cerrar genera error" do
    input = ~s("cadena sin cerrar)
    res = Lexer.tokenize(input)
    assert Enum.any?(res.errors, fn e -> elem(e,0) == :unclosed_string end)
  end

  test "caracteres no reconocidos" do
    input = "variable¿?@"
    res = Lexer.tokenize(input)
    assert length(res.errors) == 3
    assert Enum.all?(res.errors, fn e -> elem(e,0) == :unrecognized end)
  end
end
