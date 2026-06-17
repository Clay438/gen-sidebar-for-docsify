# list_to_md.ps1 - 生成 _sidebar.md (UTF-8 无 BOM)
param(
    [string]$RootPath  = ".",
    [string]$FileOut   = "_sidebar.md",
    [switch]$Flat
)

# 转义 Markdown 特殊字符
function esc($s) { $s -replace '([\[\]()!\\])', '\$1' }

$root = (Resolve-Path $RootPath).Path
Push-Location $root

$out = [System.Collections.ArrayList]::new()
$dirs = Get-ChildItem -Directory | ? { $_.Name -notmatch '^\.' } | Sort Name

foreach ($d in $dirs) {
    [void]$out.Add("# $($d.Name)")
    [void]$out.Add("")

    $files = Get-ChildItem -LiteralPath $d.FullName -Recurse -File -Filter "*.md" | Sort FullName

    if ($Flat) {
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($root.Length).TrimStart('\') -replace '\\', '/'
            [void]$out.Add("- [$(esc $f.BaseName)]($rel)")
        }
    }
    else {
        $files | Group { $_.Directory.Name } | ForEach-Object {
            if ($_.Name) {
                [void]$out.Add("## $($_.Name)")
                [void]$out.Add("")
            }
            foreach ($f in $_.Group) {
                $rel = $f.FullName.Substring($root.Length).TrimStart('\') -replace '\\', '/'
                [void]$out.Add("- [$(esc $f.BaseName)]($rel)")
            }
            [void]$out.Add("")
        }
    }
}

$utf8 = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllLines((Join-Path $root $FileOut), $out, $utf8)

Pop-Location
Write-Host "Done: $FileOut"