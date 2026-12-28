# Darkhunt Inspect in a pipeline

Run it as a step of your deployment, and every deployment leaves a record of what is really on the
server. Back to the [README](../README.md).

**Azure DevOps on Windows**, with an agent on the server and the program in `C:\Tools`:

```yaml
- powershell: |
    & C:\Tools\darkhunt-inspect.exe -out "$(Agent.TempDirectory)\inventory"
    if ($LASTEXITCODE -eq 3) { exit 0 }  # the report is written, some parts could not be read
    exit $LASTEXITCODE
  displayName: Inventory of the server
- publish: $(Agent.TempDirectory)\inventory
  artifact: inventory
```

**Azure DevOps on Linux**, with the program in `/opt/tools`:

```yaml
- bash: |
    sudo /opt/tools/darkhunt-inspect -out "$(Agent.TempDirectory)/inventory" || code=$?
    if [ "$code" = 3 ]; then exit 0; fi  # the report is written, some parts could not be read
    exit "${code:-0}"
  displayName: Inventory of the server
- publish: $(Agent.TempDirectory)/inventory
  artifact: inventory
```

**GitHub Actions**, with a runner on the server:

```yaml
jobs:
  inventory:
    runs-on: self-hosted
    steps:
      - name: Inventory of the server
        shell: bash
        run: |
          sudo /opt/tools/darkhunt-inspect -out "$RUNNER_TEMP/inventory" || code=$?
          if [ "$code" = 3 ]; then exit 0; fi  # the report is written, some parts could not be read
          exit "${code:-0}"
      - uses: actions/upload-artifact@v4
        with:
          name: inventory
          path: ${{ runner.temp }}/inventory
```

On Windows, use `shell: powershell` and the lines from the Windows step above, with
`"$env:RUNNER_TEMP\inventory"` as the folder.

In other systems it is the same: run the program, accept the [exit codes](reference.md#exit-codes) 0 and 3, and
keep the folder. For a complete report the agent or runner needs administrator rights, on Linux
`sudo` without a password. The report then leaves the
server and lies in your pipeline, so ask first if the server belongs to a customer. The tool makes the
reports; it doesn't compare two of them.
