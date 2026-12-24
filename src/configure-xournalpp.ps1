<#
.SYNOPSIS
    Safely backs up and patches Xournal++ settings.xml with Dracula theme and writing defaults.
.DESCRIPTION
    Uses PowerShell [xml] DOM manipulation (never brittle string replacement).
    Creates a timestamped backup before modifying settings.xml.
    Supports -Restore to revert to the latest backup.
    Author: Fouchane (https://github.com/fouchanee)
#>

param(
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
        $nameAttr = $Doc.CreateAttribute("name")
        $nameAttr.Value = $Name
        $node.Attributes.Append($nameAttr) | Out-Null

        $valAttr = $Doc.CreateAttribute("value")
        $valAttr.Value = $Value
        $node.Attributes.Append($valAttr) | Out-Null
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
        [System.Xml.XmlDocument]$Doc,
        [string]$DataName,
        [string]$AttrName,
        [string]$AttrType,
        [string]$AttrValue
    )

    $root = $Doc.DocumentElement
    $dataNode = $root.SelectSingleNode("data[@name='$DataName']")
    if (-not $dataNode) {
        $dataNode = $Doc.CreateElement("data")
        $dataNode.SetAttribute("name", $DataName)
        $root.AppendChild($dataNode) | Out-Null
    }

    $attrNode = $dataNode.SelectSingleNode("attribute[@name='$AttrName']")
    if (-not $attrNode) {
        $attrNode = $Doc.CreateElement("attribute")
        $attrNode.SetAttribute("name", $AttrName)
        $attrNode.SetAttribute("type", $AttrType)
        $attrNode.SetAttribute("value", $AttrValue)
        $dataNode.AppendChild($attrNode) | Out-Null
    } else {
        $attrNode.SetAttribute("type", $AttrType)
        $attrNode.SetAttribute("value", $AttrValue)
    }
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
    Write-Log "No existing settings.xml found. Creating clean Dracula configuration..." -Level INFO
    $xmlDoc = New-MinimalSettingsXml
}

# 1. Dark UI theme
Set-XournalProperty -Doc $xmlDoc -Name "darkTheme" -Value "true"

# 2. Big pen icon cursor & highlight cursor position
Set-XournalProperty -Doc $xmlDoc -Name "cursorIcon" -Value "BIG_PEN"
Set-XournalProperty -Doc $xmlDoc -Name "highlightPosition" -Value "true"

# 3. Dracula dark canvas background (#282a36) in pageTemplate
$existingTemplate = Get-XournalProperty -Doc $xmlDoc -Name "pageTemplate"
if ([string]::IsNullOrWhiteSpace($existingTemplate)) {
    $newTemplate = "xoj/template`ncopyLastPageSettings=false`nsize=595.275591x841.889764`nbackgroundType=lined`nbackgroundColor=#282a36ff`n"
    Set-XournalProperty -Doc $xmlDoc -Name "pageTemplate" -Value $newTemplate
} else {
    $lines = $existingTemplate -split "`r?`n"
    $updatedLines = New-Object System.Collections.Generic.List[string]
    $foundBgColor = $false
    foreach ($line in $lines) {
        if ($line -match '^backgroundColor=') {
            $updatedLines.Add("backgroundColor=#282a36ff")
            $foundBgColor = $true
        } elseif ($line -ne "") {
            $updatedLines.Add($line)
        }
    }
    if (-not $foundBgColor) {
        $updatedLines.Add("backgroundColor=#282a36ff")
    }
    Set-XournalProperty -Doc $xmlDoc -Name "pageTemplate" -Value (($updatedLines -join "`n") + "`n")
}

# 4. Disable showSidebar in Fullscreen (F11) view mode
$fullscreenNode = $xmlDoc.DocumentElement.SelectSingleNode("data[@name='viewModeFullscreen']")
if ($fullscreenNode) {
    $sidebarAttr = $fullscreenNode.SelectSingleNode("attribute[@name='showSidebar']")
    if ($sidebarAttr) {
        $fullscreenNode.RemoveChild($sidebarAttr) | Out-Null
    }
}
Set-XournalDataAttribute -Doc $xmlDoc -DataName "viewModeFullscreen" -AttrName "showSidebar" -AttrType "boolean" -AttrValue "false"

# Also handle string property if present in older/newer versions
$fsProp = Get-XournalProperty -Doc $xmlDoc -Name "viewModes"
if ($fsProp -and $fsProp -match 'fullscreen') {
    $fsProp = $fsProp -replace 'showSidebar=true', 'showSidebar=false'
    Set-XournalProperty -Doc $xmlDoc -Name "viewModes" -Value $fsProp
}

# 5. Auto-enable ColorShortcuts in enabled plugins list
$enabledPlugins = Get-XournalProperty -Doc $xmlDoc -Name "pluginEnabled"
if ([string]::IsNullOrWhiteSpace($enabledPlugins)) {
    Set-XournalProperty -Doc $xmlDoc -Name "pluginEnabled" -Value "ColorShortcuts"
} else {
    $pluginList = $enabledPlugins -split "[,;`r`n]+" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
    if ($pluginList -notcontains "ColorShortcuts") {
        $pluginList += "ColorShortcuts"
        Set-XournalProperty -Doc $xmlDoc -Name "pluginEnabled" -Value ($pluginList -join "`n")
    }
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
    Write-Log "Successfully patched settings.xml with Dracula theme, big pen cursor, F11 sidebar off, and ColorShortcuts enabled." -Level OK
    exit 0
} catch {
    Write-Log "Failed to write settings.xml: $($_.Exception.Message)" -Level ERROR
    exit 1
}
