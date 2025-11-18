# Autómatas y Expresiones Regulares (Resumen)

A continuación se incluyen las expresiones regulares y descripciones de los autómatas para cada token reconocido.

- Números enteros: [0-9]+
- Números decimales: [0-9]+\.[0-9]+
- Identificadores: [A-Za-z_][A-Za-z0-9_]{0,14}  (máx. 15 caracteres)
- Palabras reservadas: if, then, else, fi, for, while, do, done, function, in
- Cadenas: "(\\.|[^"])*"   (se permite escape con `\`)
- Comentario de línea: `#` hasta fin de línea
- Comentario de bloque: `/*` ... `*/`
- Operadores aritméticos: + - * / %
- Operadores comparación: == != > >= < <=
- Operadores lógicos: && || !
- Asignación: = (y combinaciones como += pueden añadirse)
- Incremento/decremento: ++ --
- Paréntesis: ( )
- Llaves: { }
- Terminal: ;
- Separador: ,

Se deben dibujar los autómatas deterministas asociados a cada expresión regular y documentar ejemplos de tokens válidos. (Adjunte diagramas en PDF cuando se genere la entrega final.)
