param([string]$OutputDirectory = (Join-Path $PSScriptRoot "databases"))
$ErrorActionPreference = "Stop"
$models = Get-Content (Join-Path $PSScriptRoot "models.json") -Raw -Encoding UTF8 | ConvertFrom-Json
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$OutputDirectory = (Resolve-Path $OutputDirectory).Path

function Add-BoundForm($access, $table) {
    $form = $access.CreateForm()
    $form.RecordSource = "SELECT * FROM [" + $table.name + "]"
    $form.Caption = $table.name
    $form.Width = 10500
    $original = $form.Name
    $top = 300
    foreach ($field in $table.fields) {
        $label = $access.CreateControl($original, 100, 0, "", "", 300, $top, 2700, 330)
        $label.Caption = $field
        $control = $access.CreateControl($original, 109, 0, "", "", 3200, $top, 6500, 340)
        $control.ControlSource = "[$field]"
        $top += 500
    }
    $access.DoCmd.Save(2, $original)
    $access.DoCmd.Close(2, $original, 1)
    $access.DoCmd.Rename("frm_" + $table.name, 2, $original)
}

function Add-BoundReport($access, $spec) {
    $report = $access.CreateReport()
    $report.RecordSource = $spec.name
    $report.Caption = $spec.name
    $original = $report.Name
    $report.Width = 10500
    $width = [int](10000 / $spec.fields.Count)
    $left = 100
    foreach ($field in $spec.fields) {
        $label = $access.CreateReportControl($original, 100, 0, "", "", $left, 100, $width-50, 320)
        $label.Caption = $field
        $control = $access.CreateReportControl($original, 109, 0, "", "", $left, 450, $width-50, 400)
        $control.ControlSource = "[$field]"
        $left += $width
    }
    $access.DoCmd.Save(3, $original)
    $access.DoCmd.Close(3, $original, 1)
    $access.DoCmd.Rename("rpt_" + $spec.name, 3, $original)
}

foreach ($model in $models) {
    $destination = Join-Path $OutputDirectory ($model.name + ".accdb")
    if (Test-Path $destination) {
        Write-Host "Already exists: $destination (not overwritten)"
        continue
    }
    $temp = Join-Path $OutputDirectory ("temporary-" + [guid]::NewGuid().ToString() + ".accdb")
    $access = $null
    $db = $null
    $ok = $false
    try {
        $access = New-Object -ComObject Access.Application
        $access.NewCurrentDatabase($temp, 12)
        $db = $access.CurrentDb()
        foreach ($sql in $model.statements) {
            try { $db.Execute([string]$sql, 128) }
            catch { throw "Access SQL failed: $sql : $_" }
        }
        foreach ($query in $model.queries) {
            $qd = $db.CreateQueryDef([string]$query.name, [string]$query.sql)
            [void][Runtime.InteropServices.Marshal]::ReleaseComObject($qd)
        }
        foreach ($table in $model.tables) { Add-BoundForm $access $table }
        foreach ($report in $model.reports) { Add-BoundReport $access $report }
        $ok = $true
    }
    finally {
        if ($null -ne $db) {
            $db.Close()
            [void][Runtime.InteropServices.Marshal]::ReleaseComObject($db)
        }
        if ($null -ne $access) {
            $access.Quit(2)
            [void][Runtime.InteropServices.Marshal]::ReleaseComObject($access)
        }
        if (-not $ok -and (Test-Path $temp)) { Remove-Item $temp -Force }
    }
    Move-Item $temp $destination
    Write-Host "Created: $destination"
}
