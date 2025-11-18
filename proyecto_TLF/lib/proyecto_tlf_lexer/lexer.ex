defmodule ProyectoTlfLexer.Lexer do
  @moduledoc """
  Analizador léxico (lexer) para un lenguaje similar a bash/sh implementado con autómatas finitos deterministas (AFD) carácter por carácter.

  NO utiliza las funciones de expresiones regulares de Elixir; el reconocimiento de tokens se implementa mediante
  máquinas de estados deterministas que escanean caracteres.
  """

  @max_ident 15

  @reserved ["if", "then", "else", "fi", "for", "while", "do", "done", "function", "in", "exit"]

  defmodule Token do
    @derive {Jason.Encoder, only: [:lexeme, :category, :line, :col]}
    defstruct [:lexeme, :category, :line, :col]
  end

  @doc "Tokeniza texto devolviendo %{tokens: [...], errors: [...]}"
  def tokenize(text) when is_binary(text) do
    chars = String.to_charlist(text)
    {tokens, errors, _line, _col} = do_tokenize(chars, 1, 1, [], [])
    %{tokens: Enum.reverse(tokens), errors: Enum.reverse(errors)}
  end

  # fin de la entrada
  defp do_tokenize([], line, col, tokens, errors), do: {tokens, errors, line, col}

  # manejo de saltos de línea: incrementar línea y reiniciar columna
  defp do_tokenize([?\n | rest], line, _col, tokens, errors) do
    do_tokenize(rest, line + 1, 1, tokens, errors)
  end

  # caracteres de espaciado en blanco: espacio(32), tabulación(9)
  defp do_tokenize([c | rest], line, col, tokens, errors) when c in [32, 9] do
    do_tokenize(rest, line, col + 1, tokens, errors)
  end

  # dígitos -> número
  defp do_tokenize([c | rest], line, col, tokens, errors) when c >= ?0 and c <= ?9 do
    {lex, remaining, new_col} = read_number([c | rest], col)
    token = %Token{lexeme: lex, category: number_category(lex), line: line, col: col}
    do_tokenize(remaining, line, new_col, [token | tokens], errors)
  end

  # identificadores/palabras clave
  defp do_tokenize([c | rest], line, col, tokens, errors) when (c >= ?a and c <= ?z) or (c >= ?A and c <= ?Z) or c == ?_ do
    {lex, remaining, new_col} = read_identifier([c | rest], col)
    category = if String.downcase(lex) in @reserved, do: "keyword", else: "identifier"
    token = %Token{lexeme: lex, category: category, line: line, col: col}
    errors = if String.length(lex) > @max_ident, do: [{:long_identifier, lex, line, col} | errors], else: errors
    do_tokenize(remaining, line, new_col, [token | tokens], errors)
  end

  # literal de cadena con comillas dobles
  defp do_tokenize([?" | rest], line, col, tokens, errors) do
    {lex, remaining, new_col, closed} = read_string(rest, col + 1, ?")
    if closed do
      token = %Token{lexeme: "\"" <> lex <> "\"", category: "string", line: line, col: col}
      do_tokenize(remaining, line, new_col, [token | tokens], errors)
    else
      errors = [{:unclosed_string, "\"" <> lex, line, col} | errors]
      do_tokenize(remaining, line, new_col, tokens, errors)
    end
  end

  # literal de cadena con comillas simples
  defp do_tokenize([?\' | rest], line, col, tokens, errors) do
    {lex, remaining, new_col, closed} = read_string(rest, col + 1, ?\')
    if closed do
      token = %Token{lexeme: "'" <> lex <> "'", category: "string", line: line, col: col}
      do_tokenize(remaining, line, new_col, [token | tokens], errors)
    else
      errors = [{:unclosed_string, "'" <> lex, line, col} | errors]
      do_tokenize(remaining, line, new_col, tokens, errors)
    end
  end

  # comentario de línea que comienza con #
  defp do_tokenize([?# | rest], line, col, tokens, errors) do
    {comment, remaining, new_col} = read_until_newline(rest, col + 1)
    token = %Token{lexeme: "#" <> comment, category: "comment_line", line: line, col: col}
    do_tokenize(remaining, line, new_col, [token | tokens], errors)
  end

  # comentario de bloque /* ... */ (puede ocupar múltiples líneas)
  defp do_tokenize([?/, ?* | rest], line, col, tokens, errors) do
    {comment_text, remaining, new_line, new_col, closed} = read_block_comment(rest, line, col + 2)
    if closed do
      token = %Token{lexeme: "/*" <> comment_text <> "*/", category: "comment_block", line: line, col: col}
      do_tokenize(remaining, new_line, new_col, [token | tokens], errors)
    else
      errors = [{:unclosed_comment, "/*" <> comment_text, line, col} | errors]
      do_tokenize(remaining, new_line, new_col, tokens, errors)
    end
  end

  # tokens de corchete para [ y ] usados en condicionales de shell
  defp do_tokenize([?[ | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "[", category: "lbracket", line: line, col: col}
    do_tokenize(rest, line, col + 1, [token | tokens], errors)
  end

  defp do_tokenize([?] | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "]", category: "rbracket", line: line, col: col}
    do_tokenize(rest, line, col + 1, [token | tokens], errors)
  end

  # expansión de variable comenzando con $
  defp do_tokenize([?$, ?( | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "$(", category: "subshell_start", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?$, ?{ | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "${", category: "variable_brace_start", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?$, next | rest], line, col, tokens, errors) when (next >= ?a and next <= ?z) or (next >= ?A and next <= ?Z) or next == ?_ do
    {id, remaining, new_col} = read_identifier([next | rest], col + 1)
    token = %Token{lexeme: "$" <> id, category: "variable", line: line, col: col}
    do_tokenize(remaining, line, new_col, [token | tokens], errors)
  end

  # operadores de múltiples caracteres
  defp do_tokenize([?+, ?+ | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "++", category: "op_incdec", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?-, ?- | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "--", category: "op_incdec", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?=, ?= | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "==", category: "op_comparison", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?!, ?= | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "!=", category: "op_comparison", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?>, ?= | rest], line, col, tokens, errors) do
    token = %Token{lexeme: ">=", category: "op_comparison", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?<, ?= | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "<=", category: "op_comparison", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end
  defp do_tokenize([?>, ?& | rest], line, col, tokens, errors) do
    token = %Token{lexeme: ">&", category: "op_redirect", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?>, ?> | rest], line, col, tokens, errors) do
    token = %Token{lexeme: ">>", category: "op_redirect", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?<, ?< | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "<<", category: "op_redirect", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?|, ?| | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "||", category: "op_logical", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  defp do_tokenize([?&, ?& | rest], line, col, tokens, errors) do
    token = %Token{lexeme: "&&", category: "op_logical", line: line, col: col}
    do_tokenize(rest, line, col + 2, [token | tokens], errors)
  end

  # tokens de un solo carácter y valor por defecto
  defp do_tokenize([c | rest], line, col, tokens, errors) do
    case c do
      ?+ -> add_tok("+", "op_arith", rest, line, col, tokens, errors)
      ?- -> add_tok("-", "op_arith", rest, line, col, tokens, errors)
      ?* -> add_tok("*", "op_arith", rest, line, col, tokens, errors)
      ?/ -> add_tok("/", "op_arith", rest, line, col, tokens, errors)
      ?% -> add_tok("%", "op_arith", rest, line, col, tokens, errors)
      ?= -> add_tok("=", "op_assign", rest, line, col, tokens, errors)
      ?> -> add_tok(">", "op_redirect", rest, line, col, tokens, errors)
      ?< -> add_tok("<", "op_redirect", rest, line, col, tokens, errors)
      ?! -> add_tok("!", "op_logical", rest, line, col, tokens, errors)
      ?( -> add_tok("(", "lparen", rest, line, col, tokens, errors)
      ?) -> add_tok(")", "rparen", rest, line, col, tokens, errors)
      ?{ -> add_tok("{", "lbrace", rest, line, col, tokens, errors)
      ?} -> add_tok("}", "rbrace", rest, line, col, tokens, errors)
      ?; -> add_tok(";", "terminal", rest, line, col, tokens, errors)
      ?, -> add_tok(",", "separator", rest, line, col, tokens, errors)
      ?| -> add_tok("|", "op_pipe", rest, line, col, tokens, errors)
      ?& -> add_tok("&", "op_background", rest, line, col, tokens, errors)
      ?$ -> add_tok("$", "variable", rest, line, col, tokens, errors)
      _ ->
        errors = [{:unrecognized, <<c::utf8>>, line, col} | errors]
        do_tokenize(rest, line, col + 1, tokens, errors)
    end
  end

  defp add_tok(lex, cat, rest, line, col, tokens, errors) do
    # Añade un token a la lista y continúa tokenizando
    token = %Token{lexeme: lex, category: cat, line: line, col: col}
    do_tokenize(rest, line, col + 1, [token | tokens], errors)
  end

  defp number_category(lex) do
    # Determina si un número es entero o decimal según la presencia de punto decimal
    if String.contains?(lex, "."), do: "number_decimal", else: "number_integer"
  end

  # leer número: entero o decimal
  defp read_number(chars, start_col) do
    {int_chars, rest, col_after_int} = consume_while(chars, start_col, fn ch -> ch >= ?0 and ch <= ?9 end)
    case rest do
      [?. | tail] ->
        {frac_chars, rest2, col_after_frac} = consume_while(tail, col_after_int + 1, fn ch -> ch >= ?0 and ch <= ?9 end)
        {IO.iodata_to_binary(int_chars) <> "." <> IO.iodata_to_binary(frac_chars), rest2, col_after_frac}
      _ ->
        {IO.iodata_to_binary(int_chars), rest, col_after_int}
    end
  end

  defp read_identifier(chars, start_col) do
    # Lee un identificador (variable) consumiendo caracteres alfanuméricos y guiones bajos
    {id_chars, rest, col_after} = consume_while(chars, start_col, fn ch -> (ch >= ?a and ch <= ?z) or (ch >= ?A and ch <= ?Z) or (ch >= ?0 and ch <= ?9) or ch == ?_ end)
    {IO.iodata_to_binary(id_chars), rest, col_after}
  end

  defp read_string(chars, start_col, quote_char) do
    # Inicia la lectura de una cadena de caracteres (string)
    do_read_string(chars, [], start_col, quote_char)
  end

  defp do_read_string([], acc, col, _quote), do: {IO.iodata_to_binary(Enum.reverse(acc)), [], col, false}

  defp do_read_string([?\\, next | rest], acc, col, quote) do
    # Procesa caracteres escapados dentro de la cadena (ej: \", \')
    do_read_string(rest, [next | [?\\ | acc]], col + 2, quote)
  end

  defp do_read_string([c | rest], acc, col, quote) when c == quote do
    # Encuentra la comilla de cierre de la cadena
    {IO.iodata_to_binary(Enum.reverse(acc)), rest, col + 1, true}
  end

  defp do_read_string([c | rest], acc, col, quote) do
    # Acumula caracteres hasta encontrar la comilla de cierre
    do_read_string(rest, [c | acc], col + 1, quote)
  end

  # leer comentario de bloque hasta '*/', puede ocupar múltiples líneas
  defp read_block_comment(chars, start_line, start_col) do
    do_read_block_comment(chars, [], start_line, start_col)
  end

  defp do_read_block_comment([], acc, line, col), do: {IO.iodata_to_binary(Enum.reverse(acc)), [], line, col, false}

  defp do_read_block_comment([?*, ?/ | rest], acc, line, col) do
    # Encuentra el cierre */ del comentario de bloque
    {IO.iodata_to_binary(Enum.reverse(acc)), rest, line, col + 2, true}
  end

  defp do_read_block_comment([?\n | rest], acc, line, _col) do
    # Maneja saltos de línea dentro del comentario de bloque
    do_read_block_comment(rest, [?\n | acc], line + 1, 1)
  end

  defp do_read_block_comment([c | rest], acc, line, col) do
    # Acumula caracteres hasta encontrar el cierre del comentario
    do_read_block_comment(rest, [c | acc], line, col + 1)
  end

  defp read_until_newline(chars, start_col) do
    # Lee un comentario de línea hasta encontrar una nueva línea
    {acc, rest, col_after} = consume_while(chars, start_col, fn ch -> ch != ?\n end)
    {IO.iodata_to_binary(acc), rest, col_after}
  end

  defp consume_while(chars, col, p) do
    # Consumidor genérico de caracteres que cumplen un predicado
    do_consume_while(chars, col, p, [])
  end

  defp do_consume_while([h | t] = chars, col, p, acc) do
    # Acumula caracteres mientras el predicado sea verdadero
    if p.(h) do
      do_consume_while(t, col + 1, p, [h | acc])
    else
      {Enum.reverse(acc), chars, col}
    end
  end

  defp do_consume_while([], col, _p, acc), do: {Enum.reverse(acc), [], col}
end
