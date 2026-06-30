Este conjunto de códigos han sido elaborados para un trabajo de final de grado con fines de investigación sobre su uso comparativo.

Es por este motivo que se considera que hay una complejidad ascendente en ellos. En orden, de menos a más complejo:
    1. César
    2. Affine
    3. Vigènere
    4. Hill
    5. AES
Cada uno de ellos está programado para CPU (lenguaje C) y GPU (lenguaje CUDA).

Por la forma en que está organizado el proyecto, todos los cyphers buscan un fichero de texto denominado como se indique en su string correspondiente (normalmente "carga[num].txt") del que cifrar la información. Por eso, si se quiere probar su funcionamiento, se debe añadir un fichero de texto con los datos a encriptar en el raíz del sistema de carpetas correspondiente.

Si se quiere añadir en otro nivel, modificar la parte del string mencionado que hace referencia al movimiento entre carpetas (a saber, se usa el símbolo "/../" para moverse un nivel atrás). Una vez ejecutado el cypher escogido, este genera un archivo con el resultado para que pueda comprobarse.

Debido a la naturaleza de las operaciones de la criptografía, a menudo puede resultar útil el uso de los comandos "xxd mi_archivo.txt" y "xxd -p mi_archivo.txt" para poder ver su contenido en hexadecimal.

Los otros dos códigos (que no son Cyphers) son:
- Calculo_Estadistico.c: Dado un fichero de texto de entrada (lo espera en su mismo nivel de carpeta) con un conjunto de números separados por saltos de línea, calcula su media, desviación estándar y margen de error. Está configurado con Z=1.65, por lo que sus cálculos son para un intervalo de confianza del 90%. Es importante que los valores estén en formato americano (usar puntos en lugar de comas para representar los decimales) y que no se añadan más saltos de línea que números.
- Generador_de_texto.c: Genera un texto aleatorio de un número de GB determinado. Se usó para generar las cargas.