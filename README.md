# SIMICS_Project: dos cores RV32I en Intel Simics

Proyecto del curso CI-0120 Arquitectura de Computadoras (Universidad de Costa Rica, II-2026).
Se implementaron dos modelos de procesador RISC-V RV32I sobre Intel Simics:

- **`rv32-atomic`**: core de un solo ciclo. Cada llamada a `execute()` extrae, decodifica, ejecuta y escribe una instrucción completa.
- **`rv32-pipeline`**: core segmentado de cuatro etapas (IF, ID, EX y WB), con registros de pipeline, *forwarding* de EX/WB a EX y *flush* de dos ciclos en saltos tomados.

Los dos cores soportan el mismo subconjunto de 30 instrucciones: aritméticas y lógicas tipo R e I, `lui`, `auipc`, los seis saltos condicionales, `jal`, `jalr` y `ebreak` para terminar. Con el mismo programa, los dos dejan exactamente los mismos registros; solo cambia la cantidad de ciclos.

## Lo que no incluye este repositorio

Los modelos se apoyan en el **framework `cosim-*` de Intel Simics** (`cosim-core.c`, `cosim-cycle.c`, etc.) y en la plantilla del curso (`rv32-core.c`, `rv32-helpers.c`, `module_load.py`, los scripts `.simics` y los archivos de compilación). Ese material es propiedad de Intel y se distribuye bajo su licencia, así que **no se incluye aquí**. Este repositorio contiene solo el código y las pruebas que escribimos nosotros, así que no compila por sí solo: hay que copiarlo dentro de un proyecto de Simics creado con la plantilla del curso.

Tampoco se incluye el programa de prueba `all-instructions.txt`, que fue provisto por el profesor.

## Contenido

```
modules/
  rv32-atomic/
    rv32-atomic.c            decodificación y execute() del core de un ciclo
    txt_loader.py            ensamblador RV32I -> código máquina
  rv32-pipeline/
    rv32-pipeline.c          las cuatro etapas, forwarding, flush y execute()
    rv32-core-pipeline.h     registros de pipeline (lo agregado a rv32-core.h)
    txt_loader.py            mismo ensamblador
targets/rv32i/programs/      programas de prueba con los valores esperados en comentarios
run-tests.ps1                corre todas las pruebas en los dos cores y compara resultados
informes/
  etapa1-investigacion-riscv.pdf   Etapa 1: investigación de RISC-V y RV32I
  etapa2-informe-final.pdf         Etapa 2: diseños, plan de verificación y resultados
```

En `rv32-atomic.c` y `rv32-pipeline.c` falta la función `rv32_disassemble()`, que viene de la plantilla; para compilar hay que agregarla de nuevo al final del archivo.

## Cómo usarlo

1. Crear un proyecto de Simics con la plantilla `rv32` del curso.
2. Copiar `modules/` y `targets/rv32i/programs/` encima del proyecto. En el core segmentado, agregar a `rv32-core.h` el contenido de `rv32-core-pipeline.h`.
3. Compilar y correr las pruebas desde la raíz del proyecto:

```powershell
powershell -ExecutionPolicy Bypass -File .\run-tests.ps1
```

Para ver el código máquina de un programa sin abrir Simics:

```
python modules/rv32-atomic/txt_loader.py targets/rv32i/programs/mixed-stress.txt
```

## Resultados

Las 8 pruebas incluidas pasan en los dos cores. En el pipeline, los ciclos cumplen `ciclos = pasos + 3 + 2 × saltos tomados`.

| Programa | pc final | Pasos | Ciclos (un ciclo) | Ciclos (pipeline) |
|---|---|---|---|---|
| pipeline-nodep | 0x3c | 16 | 16 | 19 |
| single-cycle-u | 0x38 | 15 | 15 | 18 |
| single-cycle-i | 0x4c | 20 | 20 | 23 |
| single-cycle-r | 0x40 | 17 | 17 | 20 |
| single-cycle-b | 0x7c | 30 | 30 | 49 |
| single-cycle-j | 0x70 | 19 | 19 | 38 |
| mixed-stress | 0xe0 | 117 | 117 | 184 |
| illegal-end | 0x0c | 3 | 3 | 7 |

## Autores y créditos

- **Isaías Alfaro** ([@IsaiasAlfa](https://github.com/IsaiasAlfa)): el core segmentado completo, el ensamblador en Python (`txt_loader.py`), las instrucciones U, B y J del core de un ciclo, la refactorización modular del core de un ciclo y la prueba de estrés (`mixed-stress.txt`).
- **Gabriel Bermúdez Vásquez** ([@rabixRos25](https://github.com/rabixRos25)): en el core de un ciclo, la extracción de instrucciones, `addi`, `ebreak` y las instrucciones tipo R e I, junto con sus pruebas (`single-cycle-r.txt` y `single-cycle-i.txt`).

Profesor del curso: Leonardo Villalobos Arias.

Durante el desarrollo se usó Claude (Anthropic) para explicaciones, revisión de código, diseño de programas de prueba y redacción del informe; el código de los cores lo escribimos nosotros. El detalle está en el anexo de uso de IA de cada informe.
