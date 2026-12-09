# Ejecuta todos los programas de prueba en los dos cores y compara resultados.
#
# Uso (desde la raiz del proyecto):
#   powershell -ExecutionPolicy Bypass -File .\run-tests.ps1           # compila y prueba
#   powershell -ExecutionPolicy Bypass -File .\run-tests.ps1 -NoBuild  # solo prueba
#
# Para cada programa revisa:
#   - que ambos cores se detengan en el pc esperado,
#   - que hagan los pasos esperados,
#   - que el pipeline use los ciclos esperados (pasos + 3 + 2 * saltos tomados),
#   - que los 32 registros y el pc sean identicos en los dos cores.

param([switch]$NoBuild)

$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot

# programa = pc final, pasos, ciclos del pipeline
$tests = [ordered]@{
    'pipeline-nodep'   = @('0x3c', 16, 19)
    'single-cycle-u'   = @('0x38', 15, 18)
    'single-cycle-i'   = @('0x4c', 20, 23)
    'single-cycle-r'   = @('0x40', 17, 20)
    'single-cycle-b'   = @('0x7c', 30, 49)
    'single-cycle-j'   = @('0x70', 19, 38)
    'mixed-stress'     = @('0xe0', 117, 184)
    'illegal-end'      = @('0xc', 3, 7)
}

if (-not $NoBuild) {
    foreach ($core in 'rv32-atomic', 'rv32-pipeline') {
        Write-Host "Compilando $core ..."
        $out = & .\bin\make.bat $core 2>&1 | Out-String
        if ($out -match 'error') {
            Write-Host $out
            Write-Host "La compilacion de $core fallo. Simics usaria la DLL vieja." -ForegroundColor Red
            exit 1
        }
    }
}

function Run-Core($core, $program) {
    $out = & .\simics.bat --batch-mode "targets\rv32i\$core.simics" `
        "program=targets\rv32i\programs\$program.txt" `
        -e "run-cycles 1000" -e "pregs" -e "print-time" -e "quit" 2>&1 | Out-String
    $r = @{}
    $r.regs  = ([regex]::Matches($out, '(x\d+|pc)\s+=\s+0x[0-9a-f]+') | ForEach-Object { $_.Value -replace '\s+', '' }) -join ','
    $m = [regex]::Match($out, 'cosim0\W+(\d+)\W+(\d+)')
    $r.steps  = [int]$m.Groups[1].Value
    $r.cycles = [int]$m.Groups[2].Value
    $pcm = [regex]::Match($out, 'pc\s+=\s+(0x[0-9a-f]+)')
    $r.pc = '0x{0:x}' -f [Convert]::ToInt64($pcm.Groups[1].Value, 16)
    if ($out -match 'halted at pc \S+: ebreak') { $r.stop = 'ebreak' }
    elseif ($out -match 'illegal or unsupported') { $r.stop = 'ilegal' }
    else { $r.stop = 'NO SE DETUVO' }
    return $r
}

$fail = 0
$fmt = '{0,-17} {1,-7} {2,-7} {3,6} {4,8} {5,10} {6,8}  {7}'
Write-Host ''
Write-Host ($fmt -f 'Programa', 'Parada', 'pc', 'Pasos', 'Ciclos1', 'CiclosPipe', 'Regs', 'Resultado')
Write-Host ('-' * 85)

foreach ($t in $tests.GetEnumerator()) {
    $name = $t.Key
    $exp_pc, $exp_steps, $exp_cyc = $t.Value
    $sc = Run-Core 'rv32-atomic' $name
    $pp = Run-Core 'rv32-pipeline' $name

    $problems = @()
    if ($sc.pc -ne $exp_pc -or $pp.pc -ne $exp_pc)          { $problems += "pc (esperado $exp_pc)" }
    if ($sc.steps -ne $exp_steps -or $pp.steps -ne $exp_steps) { $problems += "pasos (esperado $exp_steps)" }
    if ($sc.cycles -ne $exp_steps)                           { $problems += 'ciclos del single-cycle' }
    if ($pp.cycles -ne $exp_cyc)                             { $problems += "ciclos del pipeline (esperado $exp_cyc)" }
    if ($sc.regs -ne $pp.regs)                               { $problems += 'registros distintos entre cores' }
    if ($sc.stop -ne $pp.stop -or $sc.stop -eq 'NO SE DETUVO') { $problems += 'parada' }

    $same = if ($sc.regs -eq $pp.regs) { 'iguales' } else { 'DIFIEREN' }
    if ($problems.Count -eq 0) { $res = 'PASA'; $color = 'Green' }
    else { $res = 'FALLA: ' + ($problems -join ', '); $color = 'Red'; $fail++ }

    Write-Host ($fmt -f $name, $sc.stop, $pp.pc, $pp.steps, $sc.cycles, $pp.cycles, $same, $res) -ForegroundColor $color
}

Write-Host ('-' * 85)
if ($fail -eq 0) {
    Write-Host "Todas las pruebas pasan ($($tests.Count) de $($tests.Count))." -ForegroundColor Green
} else {
    Write-Host "$fail de $($tests.Count) pruebas fallan." -ForegroundColor Red
    exit 1
}
