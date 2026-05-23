# Start/Stop Azure VMs with Bank Holiday Rules

This repository contains two Azure DevOps pipelines that automate VM power management:

- Start pipeline: starts the VM on weekdays only when the day is not a Brazil bank holiday and not a Volvo calendar holiday.
- Stop pipeline: stops the VM every day at a fixed time.

## Repository Structure

- `azure-pipeline-start.yaml`: Scheduled pipeline to decide if VM can start.
- `azure-pipeline-stop.yaml`: Scheduled pipeline to stop the VM.
- `scripts/bank-holidays.ps1`: Calls a holiday API and sets `BankHoliday` output.
- `scripts/volvo-bank-holidays.ps1`: Reads local calendar JSON and sets `VolvoBankHoliday` output.
- `calendars/calendar_2025.json`: Example Volvo holiday calendar for 2025.

## How It Works

### Start Flow (`azure-pipeline-start.yaml`)

1. Runs on weekdays at `10:30 UTC` (`07:30 BRT`) via cron `30 10 * * Mon-Fri`.
2. Job `IsTodayBankHoliday` executes `scripts/bank-holidays.ps1`:
   - Reads `API_URL` from pipeline variable group.
   - Appends current year to URL.
   - Checks if today (`yyyy-MM-dd`) exists in API response.
   - Sets output variable `BankHoliday` to `true` or `false`.
3. Job `IsTodayVolvoBankHoliday` executes `scripts/volvo-bank-holidays.ps1`:
   - Reads `calendars/calendar_<year>.json` from repo workspace.
   - Checks if today exists in the `Date` field.
   - Sets output variable `VolvoBankHoliday` to `true` or `false`.
4. Job `StartAzureVM` runs only if both outputs are `false`:
   - `BankHoliday == false`
   - `VolvoBankHoliday == false`
   - Starts VM using `Start-AzVM`.

### Stop Flow (`azure-pipeline-stop.yaml`)

1. Runs every day at `21:00 UTC` (`18:00 BRT`) via cron `0 21 * * *`.
2. Executes `Stop-AzVM -Force` for the configured VM.

## Required Azure DevOps Setup

Both pipelines use variable group `Azure-VM-Z98295D01VM1`.

Add these variables to the group:

- `ServiceConnection`: Name of Azure RM service connection used by AzurePowerShell tasks.
- `ResourceGroupName`: Resource group that contains the VM.
- `VMName`: Target virtual machine name.
- `API_URL`: Holiday API base URL used by `bank-holidays.ps1`.

Expected `API_URL` behavior:

- The script appends the current year directly (`$API_URL + $year`).
- Example base value: `https://example/api/holidays/`
- Resulting request: `https://example/api/holidays/2026`

The API response must be a JSON array where each item includes a `date` field in `yyyy-MM-dd` format.

## Volvo Holiday Calendar Maintenance

The script expects a file named `calendar_<year>.json` inside `calendars/`.

Example for 2026:

- `calendars/calendar_2026.json`

Expected JSON structure:

```json
[
  {
    "Date": "2026-01-01",
    "Description": "Feriado"
  }
]
```

Notes:

- `Date` is compared as a string in `yyyy-MM-dd` format.
- `Description` is informational only.
- If the calendar file is missing, the Volvo holiday check defaults to `false` and VM start is allowed.

## Manual Pipeline Run

You can run either pipeline manually from Azure DevOps:

- Run `azure-pipeline-start.yaml` to test holiday checks and conditional start.
- Run `azure-pipeline-stop.yaml` to force a shutdown.

## Operational Notes

- The start pipeline is branch-scoped to `main` in schedule configuration.
- `always: true` ensures schedules run even when there are no code changes.
- Pipelines use `windows-latest` hosted agent.
