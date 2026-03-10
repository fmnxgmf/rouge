# Godot 游戏素材下载脚本
# 运行方式: powershell -ExecutionPolicy Bypass -File download_assets.ps1

$AssetsDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 下载链接清单 (OpenGameArt 直接下载链接)
$Downloads = @(
    @{
        Name = "Dungeon Tileset"
        Url = "https://opengameart.org/sites/default/files/dungeon_0.zip"
        ExtractTo = "tilesets"
    },
    @{
        Name = "Character Sprites"
        Url = "https://opengameart.org/sites/default/files/Universal-LPC-Spritesheet-Character-Generator_0.zip"
        ExtractTo = "sprites\player"
    },
    @{
        Name = "Monster Sprites"
        Url = "https://opengameart.org/sites/default/files/Skeleton_0.zip"
        ExtractTo = "sprites\enemies"
    },
    @{
        Name = "UI Elements"
        Url = "https://opengameart.org/sites/default/files/GUI_Basic_0.zip"
        ExtractTo = "sprites\ui"
    },
    @{
        Name = "Sound Effects"
        Url = "https://opengameart.org/sites/default/files/512-sound-effects-8-bit-style_0.zip"
        ExtractTo = "audio\sfx"
    }
)

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "游戏素材自动下载脚本" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan

$TempDir = Join-Path $AssetsDir "_temp"
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

foreach ($item in $Downloads) {
    Write-Host "`n正在下载: $($item.Name)" -ForegroundColor Yellow
    $ZipPath = Join-Path $TempDir "$($item.Name).zip"

    try {
        # 使用 Invoke-WebRequest 下载
        Invoke-WebRequest -Uri $item.Url -OutFile $ZipPath -UseBasicParsing

        # 解压
        $TargetDir = Join-Path $AssetsDir $item.ExtractTo
        New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

        Write-Host "解压到: $TargetDir" -ForegroundColor Gray
        Expand-Archive -Path $ZipPath -DestinationPath $TargetDir -Force

        Write-Host "完成: $($item.Name)" -ForegroundColor Green
    }
    catch {
        Write-Host "失败: $($item.Name) - $_" -ForegroundColor Red
    }
}

# 清理临时文件
Remove-Item -Path $TempDir -Recurse -Force

Write-Host "`n==================================================" -ForegroundColor Cyan
Write-Host "下载完成！请检查 assets 目录" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan

# 列出下载的内容
Write-Host "`n下载的文件结构:" -ForegroundColor Cyan
Get-ChildItem -Path $AssetsDir -Recurse -File | Select-Object FullName
