# Analizador Léxico para Shell/Bash

Este proyecto implementa un analizador léxico para un subconjunto del lenguaje shell/bash, desarrollado en Elixir. La implementación está basada en autómatas finitos deterministas sin usar las expresiones regulares del lenguaje.

## Tokens Reconocidos

El analizador reconoce los siguientes tipos de tokens:

- **Números**: Enteros (`123`) y decimales (`3.14`)
- **Identificadores**: Nombres de variables limitados a 15 caracteres
- **Palabras reservadas**: `if`, `then`, `else`, `fi`, `for`, `while`, `do`, `done`, `function`, `in`, `exit`
- **Operadores**:
  - Aritméticos: `+`, `-`, `*`, `/`, `%`
  - Comparación: `==`, `!=`, `>`, `<`, `>=`, `<=`
  - Lógicos: `&&`, `||`, `!`
  - Asignación: `=`
  - Incremento/decremento: `++`, `--`
- **Símbolos**: Paréntesis `()`, llaves `{}`, punto y coma `;`, coma `,`
- **Cadenas**: Con soporte para escape `\"` y `\'`
- **Comentarios**: De línea `#` y de bloque `/* */`

## Requisitos Previos

- Elixir 1.14 o superior
- Mix (incluido con Elixir)

## Instalación y Ejecución

1. Clonar el repositorio:
   ```bash
   git clone <url-del-repositorio>
   cd proyecto_tlf
   ```

2. Instalar dependencias:
   ```bash
   mix deps.get
   ```

3. Ejecutar las pruebas:
   ```bash
   mix test
   ```

4. Iniciar el servidor web:
   ```bash
   mix phx.server
   ```

5. Abrir http://localhost:4000 en el navegador

## Uso de la Interfaz Web

1. Escribir o pegar código en el editor
2. Hacer clic en "Analizar código" o usar Ctrl+Enter
3. Ver resultados en la tabla de tokens:
   - Lexema (texto del token)
   - Categoría léxica
   - Posición (línea y columna)

El analizador detecta los siguientes errores:
- Cadenas sin cerrar (`"texto sin cerrar`)
- Comentarios de bloque sin cerrar (`/* comentario...`)
- Identificadores que exceden 15 caracteres
- Caracteres no reconocidos

## Documentación Técnica

La documentación completa de los autómatas finitos deterministas y sus expresiones regulares se encuentra en [docs/automata_full.md](docs/automata_full.md).

## Estructura del Proyecto

- `lib/proyecto_tlf_lexer/lexer.ex`: Implementación del analizador léxico
- `lib/proyecto_tlf_lexer_web/`: Módulos del servidor web
- `priv/static/index.html`: Interfaz de usuario web
- `test/`: Pruebas unitarias y de integración
- `docs/`: Documentación técnica y diagramas

## Autores

- Nombre1 Apellido1
- Nombre2 Apellido2
- Nombre3 Apellido3

## Licencia

MIT
