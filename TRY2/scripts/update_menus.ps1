$path = 'D:\CASE STUDY\TRY2\MENUS.SQLRPGLE'
$content = Get-Content $path -Raw
$content = $content -replace "(?m)^\s+C\s+CALLP\s+SendMsg\r?\n\s+C\s+CLEAR\s+DSelection", "     C                   CALLP     SendMsg`r`n     C                   EVAL      *IN90 = *ON`r`n     C                   CLEAR                   DSelection"
$content = $content -replace "(?m)^\s+C\s+READ\s+ADMIN", "     C                   READ      ADMIN`r`n     C                   EVAL      *IN90 = *OFF"
Set-Content $path $content -Encoding UTF8 -NoNewline
Write-Output "Done updating MENUS.SQLRPGLE"
