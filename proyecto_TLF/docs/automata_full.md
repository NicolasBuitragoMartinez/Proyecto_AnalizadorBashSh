# Autómatas y Expresiones Regulares

Este documento detalla las expresiones regulares y los autómatas finitos deterministas (AFD) para cada categoría de token en nuestro analizador léxico.

## 1. Números

### 1.1 Números Enteros
**Expresión Regular**: `[0-9]+`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Integer: [0-9]
    Integer --> Integer: [0-9]
    Integer --> [*]
```

### 1.2 Números Decimales
**Expresión Regular**: `[0-9]+\.[0-9]+`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Integer: [0-9]
    Integer --> Integer: [0-9]
    Integer --> Dot: .
    Dot --> Decimal: [0-9]
    Decimal --> Decimal: [0-9]
    Decimal --> [*]
```

## 2. Identificadores
**Expresión Regular**: `[A-Za-z_][A-Za-z0-9_]{0,14}`
- Debe comenzar con letra o guion bajo
- Máximo 15 caracteres en total

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> First: [A-Za-z_]
    First --> Rest: [A-Za-z0-9_]
    Rest --> Rest: [A-Za-z0-9_]
    Rest --> [*]: <=15 chars
    First --> [*]: count=1
    Rest --> Error: >15 chars
```

## 3. Palabras Reservadas
**Lista**: if, then, else, fi, for, while, do, done, function, in, exit

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> If: i
    If --> If_f: f
    Start --> Then: t
    Then --> Then_h: h
    Then_h --> Then_e: e
    Then_e --> Then_n: n
    Start --> Else: e
    Else --> Else_l: l
    Else_l --> Else_s: s
    Else_s --> Else_e: e
    If_f --> [*]
    Then_n --> [*]
    Else_e --> [*]
```

## 4. Operadores

### 4.1 Operadores Aritméticos
**Expresión Regular**: `[+\-*/%]`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Accept: +
    Start --> Accept: -
    Start --> Accept: *
    Start --> Accept: /
    Start --> Accept: %
    Accept --> [*]
```

### 4.2 Operadores de Comparación
**Expresión Regular**: `==|!=|>|<|>=|<=`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Eq1: =
    Eq1 --> Eq2: =
    Start --> Not: !
    Not --> NotEq: =
    Start --> GT: >
    Start --> LT: <
    GT --> GTE: =
    LT --> LTE: =
    Eq2 --> [*]
    NotEq --> [*]
    GT --> [*]
    LT --> [*]
    GTE --> [*]
    LTE --> [*]
```

### 4.3 Operadores Lógicos
**Expresión Regular**: `&&|\|\||!`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> And1: &
    And1 --> And2: &
    Start --> Or1: |
    Or1 --> Or2: |
    Start --> Not: !
    And2 --> [*]
    Or2 --> [*]
    Not --> [*]
```

### 4.4 Operadores de Incremento/Decremento
**Expresión Regular**: `\+\+|\-\-`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Plus: +
    Plus --> Inc: +
    Start --> Minus: -
    Minus --> Dec: -
    Inc --> [*]
    Dec --> [*]
```

## 5. Cadenas de Caracteres
**Expresión Regular**: `"([^"\\]|\\.)*"|'([^'\\]|\\.)*'`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> String: " o '
    String --> String: [^"'\\]
    String --> Escape: \\
    Escape --> String: any
    String --> End: " o '
    End --> [*]
```

## 6. Comentarios

### 6.1 Comentario de Línea
**Expresión Regular**: `#[^\n]*`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Comment: #
    Comment --> Comment: [^\n]
    Comment --> [*]: \n
```

### 6.2 Comentario de Bloque
**Expresión Regular**: `/\*([^*]|\*[^/])*\*/`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Slash: /
    Slash --> Star: *
    Star --> Body: [^*]
    Body --> Body: [^*]
    Body --> Star2: *
    Star2 --> End: /
    Star2 --> Body: [^/]
    End --> [*]
```

## 7. Símbolos Especiales

### 7.1 Paréntesis y Llaves
**Expresión Regular**: `[\(\)\{\}]`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Accept: ( o ) o { o }
    Accept --> [*]
```

### 7.2 Terminal y Separador
**Expresión Regular**: `[;,]`

```mermaid
stateDiagram-v2
    [*] --> Start
    Start --> Accept: ; o ,
    Accept --> [*]
```

## Ejemplos de Tokens Válidos

### Números
- Enteros: `0`, `42`, `123456`
- Decimales: `0.0`, `3.14`, `42.42`

### Identificadores
- Válidos: `x`, `count`, `myVariable`, `_temp`, `MY_VAR_2`
- Inválidos: `2start` (no empieza con letra), `very_long_variable_name` (>15 chars)

### Cadenas
- Con comillas dobles: `"Hello"`, `"Escape \"quote\""`, `"Multi\nline"`
- Con comillas simples: `'World'`, `'Escape \'quote\''`, `'Tab\there'`

### Comentarios
- De línea: `# Este es un comentario`
- De bloque: `/* Este es un
comentario de
múltiples líneas */`

### Operadores
- Aritméticos: `+`, `-`, `*`, `/`, `%`
- Comparación: `==`, `!=`, `>`, `<`, `>=`, `<=`
- Lógicos: `&&`, `||`, `!`
- Incremento/Decremento: `++`, `--`

### Otros Símbolos
- Paréntesis: `(`, `)`
- Llaves: `{`, `}`
- Terminal: `;`
- Separador: `,`
