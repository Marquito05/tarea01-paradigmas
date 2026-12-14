# ============================================================================
# Makefile
# Explica: INTEGRANTE 3
#
# Un Makefile tiene "reglas" con esta forma:
#
#   objetivo: archivos de los que depende
#   <TAB> comando que construye el objetivo
#
# (la línea del comando debe partir con un TAB, no con espacios)
# ============================================================================

# Al escribir "make" se construye el ejecutable "prog".
# Depende de main.hs y Automata.hs: si alguno cambia, se vuelve a compilar.
# ghc compila main.hs y, como main.hs importa Automata, también compila
# Automata.hs automáticamente. Con "-o prog" el ejecutable se llama "prog".
prog: main.hs Automata.hs
	ghc -o prog main.hs

# Al escribir "make clean" se borran el ejecutable y los archivos
# intermedios (.o y .hi) que ghc crea al compilar.
clean:
	rm -f prog *.o *.hi
