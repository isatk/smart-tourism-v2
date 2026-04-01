$content = Get-Content 'C:\Users\Administrator\tourist-admin\docx_temp\word\document.xml' -Raw -Encoding UTF8
$text = $content -replace '<[^>]+>', ' '
$text = $text -replace '\s+', ' '
$text | Out-File -FilePath 'C:\Users\Administrator\tourist-admin\prompt_content.txt' -Encoding UTF8
Write-Host "Extracted content saved"
