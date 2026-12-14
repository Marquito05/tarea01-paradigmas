-- ============================================================================
-- Automata.hs
--
-- Módulo con toda la lógica del autómata celular elemental de una dimensión.
-- Aquí no se lee ni se imprime nada: son solo funciones puras (reciben datos
-- y devuelven datos). La lectura de argumentos y la impresión están en main.hs.
-- ============================================================================

module Automata where

-- El autómata se guarda en un registro con tres campos:
--   celdas     : la fila de células. True = viva, False = muerta.
--   regla      : el número de la regla de Wolfram (0 a 255).
--   generacion : cuántos pasos se han dado desde el inicio (parte en 0).
--
-- Al ser un registro, Haskell crea automáticamente una función por cada
-- campo para leerlo. Por ejemplo, "celdas automata" entrega la lista de
-- células de ese autómata.
data Automata = Automata
  { celdas     :: [Bool]
  , regla      :: Int
  , generacion :: Int
  }

-- Crea el autómata con el que parte la simulación: una fila de "ancho"
-- células donde solo la del centro está viva.
--   numRegla : número de regla que usará el autómata.
--   ancho    : cantidad de células de la fila.
--
-- La lista de celdas se arma recorriendo las posiciones 0, 1, ..., ancho-1.
-- Para cada posición se pregunta "posicion == centro":
--   si es el centro, la respuesta es True  (célula viva);
--   si no lo es, la respuesta es False     (célula muerta).
automataInicial :: Int -> Int -> Automata
automataInicial numRegla ancho =
  Automata
    { celdas     = [ posicion == centro | posicion <- [0 .. ancho - 1] ]
    , regla      = numRegla
    , generacion = 0
    }
  where
    -- Posición de la célula del centro (las posiciones parten en 0).
    -- "div" es la división entera. Ejemplo: 31 `div` 2 = 15.
    centro = ancho `div` 2

-- Convierte un número a binario usando exactamente "cantidad" dígitos.
-- Cada dígito se guarda como Bool: True = 1, False = 0.
-- La lista queda en el mismo orden en que se escribe el número a mano
-- (el dígito de más a la izquierda va primero).
--
-- Ejemplo: aBinario 8 30 = 00011110
--          = [False, False, False, True, True, True, True, False]
--
-- Cómo funciona (es recursiva):
--   * El ÚLTIMO dígito binario de un número es su resto al dividir por 2
--     (numero `mod` 2). Si el resto es 1, el dígito es True.
--   * Los dígitos ANTERIORES son los del número dividido por 2
--     (numero `div` 2), y se calculan llamando a la misma función
--     pidiendo un dígito menos.
--   * Caso base: si se piden 0 dígitos, la lista es vacía.
aBinario :: Int -> Int -> [Bool]
aBinario 0        _      = []
aBinario cantidad numero =
  aBinario (cantidad - 1) (numero `div` 2) ++ [numero `mod` 2 == 1]

-- Dada una vecindad (vecina izquierda, célula, vecina derecha), entrega en
-- qué posición de la lista de 8 dígitos de la regla está su resultado.
-- Se usa el mismo orden de la pauta, que siempre es este:
--
--   posición:   0    1    2    3    4    5    6    7
--   vecindad:  111  110  101  100  011  010  001  000
--
-- Son solo 8 casos posibles, así que se escribe uno por línea.
posicionVecindad :: Bool -> Bool -> Bool -> Int
posicionVecindad True  True  True  = 0   -- 111
posicionVecindad True  True  False = 1   -- 110
posicionVecindad True  False True  = 2   -- 101
posicionVecindad True  False False = 3   -- 100
posicionVecindad False True  True  = 4   -- 011
posicionVecindad False True  False = 5   -- 010
posicionVecindad False False True  = 6   -- 001
posicionVecindad False False False = 7   -- 000

-- Calcula el nuevo valor de UNA célula.
--   digitos : los 8 dígitos binarios de la regla (vienen de aBinario).
--   izq     : valor actual de la vecina izquierda.
--   cen     : valor actual de la propia célula.
--   der     : valor actual de la vecina derecha.
--
-- El operador "!!" saca el elemento de una lista que está en cierta posición
-- (contando desde 0).
--
-- Ejemplo con la regla 30 (00011110) y la vecindad 100:
--   posicionVecindad True False False = 3
--   el dígito en la posición 3 de 00011110 es 1, así que la célula queda viva.
nuevaCelda :: [Bool] -> Bool -> Bool -> Bool -> Bool
nuevaCelda digitos izq cen der = digitos !! posicionVecindad izq cen der

-- Convierte una célula en el carácter con que se dibuja en pantalla:
-- viva = '#', muerta = espacio en blanco.
mostrarCelda :: Bool -> Char
mostrarCelda True  = '#'
mostrarCelda False = ' '

-- Convierte la fila completa del autómata en un texto listo para imprimir.
-- "map" aplica mostrarCelda a cada célula de la lista, una por una.
-- (En Haskell un String es una lista de Char, por eso el resultado es texto.)
mostrar :: Automata -> String
mostrar automata = map mostrarCelda (celdas automata)

-- Entrega, para cada célula, el valor de su vecina IZQUIERDA.
-- Se logra moviendo toda la fila un lugar hacia la derecha: la última célula
-- pasa a quedar primera.
--
--   fila:               [a, b, c, d]
--   vecinasIzquierda:   [d, a, b, c]
--
-- Así, en la misma posición donde está "b" ahora aparece "a", que es su
-- vecina izquierda. La primera célula ("a") no tiene a nadie a su izquierda,
-- por eso su vecina es la última ("d"): ese es el BORDE PERIÓDICO, la fila
-- se comporta como si sus dos extremos estuvieran unidos formando un anillo.
--
--   last fila = el último elemento.
--   init fila = todos los elementos menos el último.
vecinasIzquierda :: [Bool] -> [Bool]
vecinasIzquierda []   = []
vecinasIzquierda fila = last fila : init fila

-- Entrega, para cada célula, el valor de su vecina DERECHA.
-- Es lo mismo pero moviendo la fila un lugar hacia la izquierda: la primera
-- célula pasa a quedar última.
--
--   fila:             [a, b, c, d]
--   vecinasDerecha:   [b, c, d, a]
--
-- La última célula ("d") no tiene a nadie a su derecha, por eso su vecina es
-- la primera ("a"): el otro lado del borde periódico.
vecinasDerecha :: [Bool] -> [Bool]
vecinasDerecha []                = []
vecinasDerecha (primera : resto) = resto ++ [primera]

-- Calcula la fila nueva completa. Recibe los dígitos de la regla y tres
-- listas del mismo largo que se recorren al mismo tiempo:
--   la lista de vecinas izquierdas, la lista de células y la lista de
--   vecinas derechas.
--
-- En cada llamada se toma el primer elemento de cada lista (izq, cen, der),
-- con ellos se calcula la célula nueva, y se sigue recursivamente con el
-- resto de las tres listas. Cuando las listas se acaban, se termina.
aplicarRegla :: [Bool] -> [Bool] -> [Bool] -> [Bool] -> [Bool]
aplicarRegla digitos (izq : izqs) (cen : cens) (der : ders) =
  nuevaCelda digitos izq cen der : aplicarRegla digitos izqs cens ders
aplicarRegla _ _ _ _ = []

-- Avanza el autómata UNA generación: recibe un autómata y entrega otro nuevo.
-- (No se modifica el autómata recibido; en Haskell los datos no cambian,
-- se construye uno nuevo.)
--
-- Todas las células nuevas se calculan mirando la fila ACTUAL, nunca la fila
-- que se está construyendo.
paso :: Automata -> Automata
paso automata =
  Automata
    { celdas     = aplicarRegla digitos izquierdas actuales derechas
    , regla      = regla automata            -- la regla no cambia
    , generacion = generacion automata + 1   -- se avanzó una generación
    }
  where
    actuales   = celdas automata              -- la fila de ahora
    digitos    = aBinario 8 (regla automata)  -- la regla escrita en 8 dígitos
    izquierdas = vecinasIzquierda actuales    -- vecina izquierda de cada una
    derechas   = vecinasDerecha actuales      -- vecina derecha de cada una
