-- ============================================================================
-- main.hs
--
-- Programa principal. Aquí está todo lo que tiene que ver con el "mundo
-- exterior": leer los argumentos de la terminal e imprimir en pantalla.
-- La lógica del autómata está en el módulo Automata (archivo Automata.hs).
--
-- Se ejecuta así:   ./prog <regla> <ancho> <generaciones>
-- Ejemplo:          ./prog 90 31 8
-- ============================================================================

-- getArgs entrega los argumentos escritos en la terminal después de ./prog
import System.Environment (getArgs)

-- Nuestro módulo: trae Automata, automataInicial, paso, mostrar, etc.
import Automata

-- Imprime una generación por línea hasta completar "total" líneas.
--   total    : cuántas generaciones hay que mostrar.
--   automata : el autómata en su estado actual.
--
-- Usa el campo "generacion" del autómata como contador: parte en 0 y aumenta
-- en 1 cada vez que se aplica "paso".
--   * Si ya se mostraron todas las generaciones, no se hace nada más.
--   * Si no, se imprime la fila actual y se repite con el autómata avanzado
--     un paso.
-- Con total = 8 se imprimen las generaciones 0, 1, ..., 7 (8 líneas),
-- igual que en el ejemplo de la pauta.
simular :: Int -> Automata -> IO ()
simular total automata =
  if generacion automata >= total
    then return ()
    else do
      putStrLn (mostrar automata)
      simular total (paso automata)

-- Punto de entrada del programa.
main :: IO ()
main = do
  -- Lista con los argumentos, todos como texto. Ejemplo: ["90", "31", "8"]
  argumentos <- getArgs
  case argumentos of
    -- Caso correcto: llegaron exactamente 3 argumentos.
    [textoRegla, textoAncho, textoGeneraciones] -> do
      -- "read" convierte un texto en número. Ejemplo: "90" pasa a ser 90.
      let numRegla     = read textoRegla        :: Int
      let ancho        = read textoAncho        :: Int
      let generaciones = read textoGeneraciones :: Int
      -- Se crea el autómata inicial (una célula viva al centro) y se simula.
      simular generaciones (automataInicial numRegla ancho)
    -- Cualquier otra cantidad de argumentos: se muestra cómo se usa.
    _ -> putStrLn "Uso: ./prog <regla> <ancho> <generaciones>"
