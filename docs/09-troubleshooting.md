# 09 Troubleshooting

Start with `bloom doctor`: it checks each part and says how to fix what's missing. Then `bloom status`.

| What you see | What to do |
|---|---|
| `command not found: bloom` | Open a new Terminal window. If it still happens, run `bash ~/.software-factory/runner/setup.sh` again (it repairs the command) |
| `command not found: claude` | Open a new Terminal window, or run `setup.sh` again |
| The run didn't happen | `bloom status`. Was the brief labelled `approved` by you before the run time? Was the Mac on? Is it paused? |
| The brief wasn't raised | `bloom brief` raises it now |
| "could not get the GitHub App's token" | The App's key or ID is wrong, or the App was uninstalled. `bloom doctor`, then ask Claude to redo the GitHub App step (`/factory-setup` in Claude, in your project folder) |
| The run stopped at the usage limit | Nothing is lost; the summary says what's unfinished and the next run carries on. Consider fewer tickets per run, `bloom pause` until the limit resets, or Max |
| "key for scheduled runs" missing or expired | Run `setup.sh` again: step 5 makes a new one |
| A skill isn't there | Skills load when Claude starts: exit Claude and start again. Still missing: `bash ~/.software-factory/runner/lib/steps/30-skills.sh bloom` |
| Something went live that shouldn't have | Open the release pull request on GitHub and press **Revert**; then tell the crew in `bloom discuss` |
| You want to start over on one step | In your project folder, start Claude and type `/factory-setup`: it checks what's done and continues |

**Logs** are in your project folder, `.runs/logs/` (`bloom logs` opens the folder), and `.runs/history.log`
has one line per event. When asking for help, `bloom discuss` can read them for you.
