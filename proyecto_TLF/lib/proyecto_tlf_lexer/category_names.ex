defmodule ProyectoTlfLexer.CategoryNames do
  @doc "Translate token categories to Spanish"
  def to_spanish(category) do
    case category do
      "identifier" -> "identificador"
      "keyword" -> "palabra_reservada"
      "string" -> "cadena"
      "comment_line" -> "comentario_linea"
      "comment_block" -> "comentario_bloque"
      "number_integer" -> "entero"
      "number_decimal" -> "decimal"
      "op_arith" -> "operador_aritmetico"
      "op_comparison" -> "operador_comparacion"
      "op_logical" -> "operador_logico"
      "op_assign" -> "operador_asignacion"
      "op_incdec" -> "operador_incremento"
      "lparen" -> "parentesis_izq"
      "rparen" -> "parentesis_der"
      "lbrace" -> "llave_izq"
      "rbrace" -> "llave_der"
      "lbracket" -> "corchete_izq"
      "rbracket" -> "corchete_der"
      "terminal" -> "terminal"
      "separator" -> "separador"
      "variable" -> "variable"
      _ -> category
    end
  end
end
