<#
.SYNOPSIS
    Safely backs up and patches Xournal++ settings.xml with Abyss or Classic Light theme and mouse bindings.
.DESCRIPTION
    Uses PowerShell [xml] DOM manipulation (never brittle string replacement).
    Fixes the blue page background bug by writing 6-digit #RRGGBB in pageTemplate
    and matching ARGB integer in backgroundColor.
    Configures Right-Click -> eraser (deleteStroke) and Middle-Click -> laserPointerPen (1.3.0+).
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
    [ValidateSet("Abyss", "Light", "")]
    [string]$Theme = "",

    [switch]$Restore
)

. (Join-Path $PSScriptRoot "common.ps1")

$configDir = Join-Path $env:LOCALAPPDATA "xournalpp"
$settingsPath = Join-Path $configDir "settings.xml"

if (-not (Assert-XournalppClosed)) {
    exit 1
}

if ($Restore) {
    if (-not (Test-Path -LiteralPath $configDir)) {
        Write-Log "No Xournal++ config directory found at $configDir." -Level WARN
        exit 0
    }

    $backups = Get-ChildItem -LiteralPath $configDir -Filter "settings.xml.bak.*" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending

    if (-not $backups -or $backups.Count -eq 0) {
        Write-Log "No settings.xml backup found in $configDir." -Level WARN
        exit 0
    }

    $latestBackup = $backups[0]
    try {
        Copy-Item -LiteralPath $latestBackup.FullName -Destination $settingsPath -Force
        Write-Log "Restored settings.xml from backup: $($latestBackup.Name)" -Level OK
        exit 0
    } catch {
        Write-Log "Failed to restore backup: $($_.Exception.Message)" -Level ERROR
        exit 1
    }
}

if ([string]::IsNullOrWhiteSpace($Theme)) {
    Write-Host ""
    Write-Host "  Select theme profile:" -ForegroundColor White
    Write-Host "    [1] Abyss (Default Dark: #13141a canvas, dark UI, high-contrast palette)" -ForegroundColor Cyan
    Write-Host "    [2] Classic Light (#ffffff canvas, light UI, high-contrast ink palette)" -ForegroundColor Cyan
    $tChoice = Read-Host "  Choice [1/2] (default 1)"
    $Theme = if ($tChoice -eq "2") { "Light" } else { "Abyss" }
}

if (-not (Test-Path -LiteralPath $configDir)) {
    New-Item -ItemType Directory -Path $configDir -Force | Out-Null
    Write-Log "Created Xournal++ config directory: $configDir" -Level INFO
}

function New-MinimalSettingsXml {
    $doc = New-Object System.Xml.XmlDocument
    $decl = $doc.CreateXmlDeclaration("1.0", "UTF-8", $null)
    $doc.AppendChild($decl) | Out-Null
    $root = $doc.CreateElement("settings")
    $doc.AppendChild($root) | Out-Null
    return $doc
}

function Set-XournalProperty {
    param(
        [System.Xml.XmlDocument]$Doc,
        [string]$Name,
        [string]$Value
    )

    $root = $Doc.DocumentElement
    $node = $root.SelectSingleNode("property[@name='$Name']")
    if (-not $node) {
        $node = $Doc.CreateElement("property")
        $node.SetAttribute("name", $Name)
        $node.SetAttribute("value", $Value)
        $root.AppendChild($node) | Out-Null
    } else {
        $node.SetAttribute("value", $Value)
    }
}

function Get-XournalProperty {
    param(
        [System.Xml.XmlDocument]$Doc,
        [string]$Name
    )
    $node = $Doc.DocumentElement.SelectSingleNode("property[@name='$Name']")
    if ($node) { return $node.GetAttribute("value") }
    return $null
}

function Set-XournalDataAttribute {
    param(
        [System.Xml.XmlElement]$ParentNode,
        [System.Xml.XmlDocument]$Doc,
        [string]$AttrName,
        [string]$AttrType,
        [string]$AttrValue
    )

    $attrNode = $ParentNode.SelectSingleNode("attribute[@name='$AttrName']")
    if (-not $attrNode) {
        $attrNode = $Doc.CreateElement("attribute")
        $attrNode.SetAttribute("name", $AttrName)
        $attrNode.SetAttribute("type", $AttrType)
        $attrNode.SetAttribute("value", $AttrValue)
        $ParentNode.AppendChild($attrNode) | Out-Null
    } else {
        $attrNode.SetAttribute("type", $AttrType)
        $attrNode.SetAttribute("value", $AttrValue)
    }
}

function Get-OrCreateDataNode {
    param(
        [System.Xml.XmlElement]$Parent,
        [System.Xml.XmlDocument]$Doc,
        [string]$Name
    )
    $node = $Parent.SelectSingleNode("data[@name='$Name']")
    if (-not $node) {
        $node = $Doc.CreateElement("data")
        $node.SetAttribute("name", $Name)
        $Parent.AppendChild($node) | Out-Null
    }
    return $node
}

$xmlDoc = $null
if (Test-Path -LiteralPath $settingsPath -PathType Leaf) {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backupPath = "$settingsPath.bak.$timestamp"
    try {
        Copy-Item -LiteralPath $settingsPath -Destination $backupPath -Force
        Write-Log "Backed up existing settings.xml to: $(Split-Path -Leaf $backupPath)" -Level OK
    } catch {
        Write-Log "Failed to create backup of settings.xml: $($_.Exception.Message)" -Level ERROR
        exit 1
    }

    try {
        $rawContent = Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8
        if ([string]::IsNullOrWhiteSpace($rawContent)) {
            throw "settings.xml is empty."
        }
        $xmlDoc = New-Object System.Xml.XmlDocument
        $xmlDoc.PreserveWhitespace = $true
        $xmlDoc.LoadXml($rawContent)
        if (-not $xmlDoc.DocumentElement -or $xmlDoc.DocumentElement.Name -ne "settings") {
            throw "Root element is not <settings>."
        }
    } catch {
        Write-Log "Existing settings.xml is malformed ($($_.Exception.Message)). Generating clean minimal config..." -Level WARN
        $xmlDoc = New-MinimalSettingsXml
    }
} else {
    Write-Log "No existing settings.xml found. Creating clean $Theme configuration..." -Level INFO
    $xmlDoc = New-MinimalSettingsXml
}

# Theme values
if ($Theme -eq "Light") {
    $pageHex6 = "#ffffff"
    $backdropArgb = "4294178294"   # 0xFFF3F4F6 light neutral backdrop
    $darkThemeVal = "false"
    $themeVariantVal = "forceLight"
    $penColorHex = "ff111827"
} else {
    $pageHex6 = "#13141a"
    $backdropArgb = "4279440410"   # 0xFF13141A Abyss backdrop
    $darkThemeVal = "true"
    $themeVariantVal = "forceDark"
    $penColorHex = "ffe6edf3"
}

# 1. UI Theme
Set-XournalProperty -Doc $xmlDoc -Name "darkTheme" -Value $darkThemeVal
Set-XournalProperty -Doc $xmlDoc -Name "themeVariant" -Value $themeVariantVal

# 2. Big pen cursor & NO yellow highlight circle
Set-XournalProperty -Doc $xmlDoc -Name "cursorIcon" -Value "BIG_PEN"
Set-XournalProperty -Doc $xmlDoc -Name "stylusCursorType" -Value "big"
Set-XournalProperty -Doc $xmlDoc -Name "highlightPosition" -Value "false"

# 3. Fix Blue Page Background Bug: use 6-digit #RRGGBB in pageTemplate + plain backgroundType
Set-XournalProperty -Doc $xmlDoc -Name "backgroundColor" -Value $backdropArgb
$existingTemplate = Get-XournalProperty -Doc $xmlDoc -Name "pageTemplate"
if ([string]::IsNullOrWhiteSpace($existingTemplate)) {
    $newTemplate = "xoj/template`ncopyLastPageSize=false`ncopyLastPageSettings=false`nsize=595.275591x841.889764`nbackgroundType=plain`nbackgroundColor=$pageHex6`n"
    Set-XournalProperty -Doc $xmlDoc -Name "pageTemplate" -Value $newTemplate
} else {
    $lines = $existingTemplate -split "`r?`n"
    $updatedLines = New-Object System.Collections.Generic.List[string]
    $foundBgColor = $false
    $foundBgType = $false
    $foundCopyLast = $false
    foreach ($line in $lines) {
        if ($line -match '^backgroundColor=') {
            $updatedLines.Add("backgroundColor=$pageHex6")
            $foundBgColor = $true
        } elseif ($line -match '^backgroundType=') {
            $updatedLines.Add("backgroundType=plain")
            $foundBgType = $true
        } elseif ($line -match '^copyLastPageSettings=') {
            $updatedLines.Add("copyLastPageSettings=false")
            $foundCopyLast = $true
        } elseif ($line -ne "") {
            $updatedLines.Add($line)
        }
    }
    if (-not $foundCopyLast) { $updatedLines.Add("copyLastPageSettings=false") }
    if (-not $foundBgType)   { $updatedLines.Add("backgroundType=plain") }
    if (-not $foundBgColor)  { $updatedLines.Add("backgroundColor=$pageHex6") }
    Set-XournalProperty -Doc $xmlDoc -Name "pageTemplate" -Value (($updatedLines -join "`n") + "`n")
}

# 4. Default Pen color inside <data name="tools"><data name="pen">
$toolsNode = Get-OrCreateDataNode -Parent $xmlDoc.DocumentElement -Doc $xmlDoc -Name "tools"
$penNode = Get-OrCreateDataNode -Parent $toolsNode -Doc $xmlDoc -Name "pen"
Set-XournalDataAttribute -ParentNode $penNode -Doc $xmlDoc -AttrName "color" -AttrType "hex" -AttrValue $penColorHex

# 5. Disable showSidebar in Fullscreen (F11) view mode
Set-XournalProperty -Doc $xmlDoc -Name "fullscreenViewModeAttributes" -Value "goFullscren,showToolbar"
$fsDataNode = Get-OrCreateDataNode -Parent $xmlDoc.DocumentElement -Doc $xmlDoc -Name "viewModeFullscreen"
Set-XournalDataAttribute -ParentNode $fsDataNode -Doc $xmlDoc -AttrName "showSidebar" -AttrType "boolean" -AttrValue "false"

# 6. Upgraded Mouse Bindings in <data name="buttonConfig">
$buttonConfig = Get-OrCreateDataNode -Parent $xmlDoc.DocumentElement -Doc $xmlDoc -Name "buttonConfig"

# Right Click -> Eraser (deleteStroke)
$rightBtn = Get-OrCreateDataNode -Parent $buttonConfig -Doc $xmlDoc -Name "right"
Set-XournalDataAttribute -ParentNode $rightBtn -Doc $xmlDoc -AttrName "tool" -AttrType "string" -AttrValue "eraser"
Set-XournalDataAttribute -ParentNode $rightBtn -Doc $xmlDoc -AttrName "eraserMode" -AttrType "string" -AttrValue "deleteStroke"
Set-XournalDataAttribute -ParentNode $rightBtn -Doc $xmlDoc -AttrName "size" -AttrType "string" -AttrValue "none"

# Middle Click -> laserPointerPen on Xournal++ 1.3.0+, else safe default (hand)
$xppInfo = Find-XournalppInstallation
$supportsLaser = $false
if ($xppInfo.Installed -and $xppInfo.Version) {
    try {
        $parsedVer = [version](($xppInfo.Version -split '[-+ ]')[0])
        if ($parsedVer -ge [version]"1.3.0") {
            $supportsLaser = $true
        }
    } catch {}
}

$middleBtn = Get-OrCreateDataNode -Parent $buttonConfig -Doc $xmlDoc -Name "middle"
if ($supportsLaser) {
    Set-XournalDataAttribute -ParentNode $middleBtn -Doc $xmlDoc -AttrName "tool" -AttrType "string" -AttrValue "laserPointerPen"
    Set-XournalDataAttribute -ParentNode $middleBtn -Doc $xmlDoc -AttrName "size" -AttrType "string" -AttrValue "none"
    Write-Log "Configured Middle Click -> laserPointerPen (Xournal++ $($xppInfo.Version))." -Level INFO
} else {
    Set-XournalDataAttribute -ParentNode $middleBtn -Doc $xmlDoc -AttrName "tool" -AttrType "string" -AttrValue "hand"
    Set-XournalDataAttribute -ParentNode $middleBtn -Doc $xmlDoc -AttrName "size" -AttrType "string" -AttrValue "none"
    Write-Log "Xournal++ < 1.3.0 or version undetected; keeping Middle Click as 'hand' tool." -Level WARN
}

# 7. Auto-enable ColorShortcuts cleanly
$enabledPlugins = Get-XournalProperty -Doc $xmlDoc -Name "pluginEnabled"
if ([string]::IsNullOrWhiteSpace($enabledPlugins)) {
    Set-XournalProperty -Doc $xmlDoc -Name "pluginEnabled" -Value "ColorShortcuts"
} else {
    $pluginList = @($enabledPlugins -split "[,;`r`n]+" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" -and $_ -notmatch 'ColorShortcuts' })
    $pluginList += "ColorShortcuts"
    Set-XournalProperty -Doc $xmlDoc -Name "pluginEnabled" -Value ($pluginList -join "`n")
}

# Save cleanly with UTF-8 (no BOM)
try {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $writerSettings = New-Object System.Xml.XmlWriterSettings
    $writerSettings.Indent = $true
    $writerSettings.IndentChars = "  "
    $writerSettings.Encoding = $utf8NoBom
    $writer = [System.Xml.XmlWriter]::Create($settingsPath, $writerSettings)
    $xmlDoc.Save($writer)
    $writer.Close()
    Write-Log "Applied '$Theme' theme ($pageHex6 plain canvas, highlightPosition=false, right-click deleteStroke, F11 sidebar off)." -Level OK
    exit 0
} catch {
    Write-Log "Failed to write settings.xml: $($_.Exception.Message)" -Level ERROR
    exit 1
}
