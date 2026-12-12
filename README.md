# Tarea 1: Autómata celular 1D

**INFO188 – 2026** · Profesor: Cristóbal A. Navarro

| Integrante | Nombre | Parte a cargo |
|---|---|---|
| Integrante 1 | _(completar nombre)_ | Modelo del autómata, condición inicial y programa principal (`main.hs`) |
| Integrante 2 | _(completar nombre)_ | Regla de Wolfram y dibujo de la fila |
| Integrante 3 | _(completar nombre)_ | Bordes periódicos, cálculo de una generación (`paso`) y `Makefile` |

## 1. Descripción

Este proyecto implementa en Haskell un **autómata celular elemental unidimensional**.

El autómata es una fila de células, cada una **viva** o **muerta**. El tiempo avanza por generaciones: en cada generación, el nuevo valor de una célula depende solo de tres cosas: su vecina izquierda, ella misma y su vecina derecha. Qué resultado corresponde a cada combinación lo decide una **regla de Wolfram**, que es un número entre 0 y 255.

El programa recibe la regla, el ancho de la fila y la cantidad de generaciones, parte con una sola célula viva al centro e imprime una línea por generación (`#` = viva, espacio = muerta).

## 2. Estructura del proyecto

| Archivo | Contenido |
|---|---|
| `main.hs` | Programa principal: lee los argumentos, crea el autómata inicial e imprime cada generación. |
| `Automata.hs` | Módulo `Automata`: el tipo de dato y todas las funciones puras (regla, bordes periódicos, `paso`, `mostrar`). |
| `Makefile` | Compila el proyecto y genera el ejecutable `prog`. |
| `README.md` | Este informe. |

## 3. Compilación y ejecución

**Requisitos:** `ghc` y `make`. El proyecto solo usa la biblioteca base de Haskell, no necesita instalar paquetes adicionales.

Compilar:

```
make
```

Ejecutar:

```
./prog <regla> <ancho> <generaciones>
```

- `<regla>`: número de la regla de Wolfram, de 0 a 255.
- `<ancho>`: cantidad de células de la fila.
- `<generaciones>`: cantidad de generaciones (líneas) que se imprimen. La primera línea es el estado inicial.

Ejemplo:

```
./prog 90 31 8
```

Borrar el ejecutable y los archivos intermedios de la compilación:

```
make clean
```

## 4. Cómo funciona

### 4.1 Modelo del autómata

El autómata se modela como un registro, tal como sugiere la pauta:

```haskell
data Automata = Automata
  { celdas     :: [Bool]
  , regla      :: Int
  , generacion :: Int
  }
```

- `celdas`: la fila de células (`True` = viva, `False` = muerta).
- `regla`: el número de la regla de Wolfram.
- `generacion`: cuántos pasos se han dado desde el inicio (parte en 0).

Una generación es la función `paso :: Automata -> Automata`: recibe un autómata y entrega uno nuevo con la fila siguiente y el contador de generación aumentado en 1.

### 4.2 Regla de Wolfram

Una célula y sus dos vecinas pueden estar en 8 combinaciones distintas (2 × 2 × 2), y siempre se ordenan igual: de `111` a `000`. El número de regla, escrito en binario con 8 dígitos, indica el nuevo valor de la célula en cada uno de esos 8 casos.

Ejemplo con la regla 30, que en binario es `00011110`:

| Posición | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Vecindad | 111 | 110 | 101 | 100 | 011 | 010 | 001 | 000 |
| Nuevo valor (regla 30) | 0 | 0 | 0 | 1 | 1 | 1 | 1 | 0 |

En el código esto se hace con tres funciones:

1. `aBinario 8 numeroDeRegla` convierte la regla en una lista de 8 dígitos (como `Bool`), en el mismo orden de la tabla. Es recursiva: el último dígito es el resto de dividir por 2 y los dígitos anteriores se obtienen del número dividido por 2.
2. `posicionVecindad izq cen der` indica en qué posición de esa lista está el resultado de una vecindad. Son los 8 casos de la tabla escritos uno por uno (por ejemplo, la vecindad `100` está en la posición 3).
3. `nuevaCelda digitos izq cen der` saca de la lista el dígito que está en esa posición. Ese es el nuevo valor de la célula.

Así, con la regla 30 una célula muerta cuya vecina izquierda está viva y cuya vecina derecha está muerta (vecindad `100`) pasa a estar viva.

### 4.3 Bordes periódicos

La primera célula de la fila no tiene vecina izquierda y la última no tiene vecina derecha. Con bordes periódicos, la fila se trata como un anillo: la vecina izquierda de la primera célula es la última, y la vecina derecha de la última es la primera.

Para lograrlo se construyen dos listas a partir de la fila actual:

| Lista | Posición 0 | Posición 1 | Posición 2 | Posición 3 |
|---|---|---|---|---|
| Fila actual | a | b | c | d |
| `vecinasIzquierda` (la última pasa al principio) | d | a | b | c |
| `vecinasDerecha` (la primera pasa al final) | b | c | d | a |

Leyendo la tabla por columnas se obtiene la vecindad completa de cada célula. Por ejemplo, la de `a` es (`d`, `a`, `b`).

### 4.4 Cálculo de una generación

La función `paso` hace lo siguiente:

1. Convierte la regla del autómata en sus 8 dígitos con `aBinario`.
2. Construye la lista de vecinas izquierdas y la lista de vecinas derechas.
3. Con `aplicarRegla` recorre al mismo tiempo las tres listas (vecinas izquierdas, células y vecinas derechas) y calcula cada célula nueva con `nuevaCelda`.
4. Entrega un autómata nuevo con la fila calculada, la misma regla y `generacion + 1`.

Todas las células nuevas se calculan a partir de la fila actual, por lo que el orden en que se recorren no afecta el resultado.

### 4.5 Condición inicial y simulación

`automataInicial numRegla ancho` crea una fila de `ancho` células en la que solo está viva la de la posición `ancho div 2` (el centro), con `generacion = 0`.

En `main.hs`:

1. `main` lee los tres argumentos con `getArgs` y los convierte a número con `read`. Si no se entregan exactamente tres argumentos, muestra el modo de uso.
2. `simular` imprime la fila actual con `mostrar` y se llama a sí misma con el autómata avanzado un paso. Usa el campo `generacion` como contador y se detiene cuando ya imprimió la cantidad de generaciones pedida.

`mostrar` convierte cada célula en un carácter: `#` si está viva y un espacio si está muerta.

## 5. Ejemplos de ejecución

Regla 90, ancho 31, 8 generaciones (el ejemplo de la pauta):

```
$ ./prog 90 31 8
               #
              # #
             #   #
            # # # #
           #       #
          # #     # #
         #   #   #   #
        # # # # # # # #
```

Regla 30, ancho 31, 16 generaciones:

```
$ ./prog 30 31 16
               #
              ###
             ##  #
            ## ####
           ##  #   #
          ## #### ###
         ##  #    #  #
        ## ####  ######
       ##  #   ###     #
      ## #### ##  #   ###
     ##  #    # #### ##  #
    ## ####  ## #    # ####
   ##  #   ###  ##  ## #   #
  ## #### ##  ### ###  ## ###
 ##  #    # ###   #  ###  #  #
## ####  ## #  # #####  #######
```

Regla 90, ancho 11, 8 generaciones. Aquí se ven los bordes periódicos: cuando el patrón llega a los extremos (sexta línea), en la línea siguiente cada extremo usa como vecina a la célula del extremo opuesto.

```
$ ./prog 90 11 8
     #
    # #
   #   #
  # # # #
 #       #
# #     # #
#  #   #  #
### # # ###
```

## 6. Requisitos de la pauta

| Requisito | Dónde se cumple |
|---|---|
| 1. Autómata como registro y `paso :: Automata -> Automata` | `Automata.hs`: `data Automata` y `paso` |
| 2. Reglas de Wolfram (0 a 255) con bordes periódicos | `Automata.hs`: `aBinario`, `posicionVecindad`, `nuevaCelda`, `vecinasIzquierda`, `vecinasDerecha`, `aplicarRegla` |
| 3. Ejecución `./prog <regla> <ancho> <generaciones>` con una célula viva al centro | `main.hs` y `automataInicial` en `Automata.hs` |
| Proyecto con `main.hs`, un módulo `*.hs` y un `Makefile` | `main.hs`, `Automata.hs`, `Makefile` |
