$path = 'D:\CASE STUDY\TRY2\BOFTRN.SQLRPGLE'
$content = Get-Content $path -Raw
$content = $content -replace "SendMsg\('BOF0005'\)", "SendMsg('ADM0005')"
Set-Content $path $content -Encoding UTF8 -NoNewline
$remaining = (Select-String -Path $path -Pattern "BOF0005").Count
Write-Output "Remaining BOF0005 occurrences: $remaining"
