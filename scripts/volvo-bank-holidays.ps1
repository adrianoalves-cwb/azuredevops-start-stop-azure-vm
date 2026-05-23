$systemDefaultWorkingDirectory = $env:SYSTEM_DEFAULT_WORKING_DIRECTORY

$year = (Get-Date).Year
$calendarName = 'calendar_' + $year + '.json'
$calendarPath = $systemDefaultWorkingDirectory + $calendarName

Write-Host "calendarPath: " $calendarPath

if (Test-Path $calendarPath -PathType Leaf) 
{
    $calendar = Get-Content -Path $calendarPath -Raw | ConvertFrom-Json

} 
else 
{
    Write-Host "Calendar file $calendarName could not be found! Script is terminating and the VM will be started..."
    Write-Host "##vso[task.setvariable variable=VolvoBankHoliday;isOutput=true]false"
    exit 0
}

Function volvoBankHoliday()
{

    $today = Get-Date -Format ("yyyy-MM-dd")
    Write-Host "Today´s Date: " $today

    foreach ($day in $calendar)
    {
        if ($today -eq $day.Date)
        {
            Write-Host "Volvo Bank Holiday: " $day.Date
            Write-Host "Holiday Tipe: " $day.Description
            return $true
        }
    }

    return $false
}


$IsVolvoBankHoliday = volvoBankHoliday

if ($IsVolvoBankHoliday -eq $false)
{
    Write-host "Today is NOT a Volvo bank holiday. The VM can be started!"
    Write-Host "##vso[task.setvariable variable=VolvoBankHoliday;isOutput=true]false"
}
else
{
    Write-host "Today is a Volvo bank holiday. The VM will NOT be started!"
    Write-Host "##vso[task.setvariable variable=VolvoBankHoliday;isOutput=true]true"
}