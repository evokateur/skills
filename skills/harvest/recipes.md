# hrvst recipes

Prerequisite: in the Claude Code sandbox, `hrvst` fails with "fetch failed" because Node's built-in `fetch` ignores the sandbox's `HTTPS_PROXY`. On Node 24.5+ or 22.21+, setting `NODE_USE_ENV_PROXY=1` in the `env` block of `~/.claude/settings.json` fixes it, and `NO_UPDATE_NOTIFIER=1` silences the "update check failed" box (the sandbox blocks writes to `~/.config`). Check with `echo $NODE_USE_ENV_PROXY` and `node --version`. With both set, `hrvst` runs sandboxed and can be piped and chained. The sandbox still blocks writes to `~/.hrvst/`, so some commands (seen with `alias list`) print their output and then fail with `EPERM … session.json`. API writes (`time-entries create`/`update`) worked regardless. In auto mode, API calls also need `api.harvestapp.com` in the command's `allowed_domains`; `alias list` is local and needs no network. Use `--fields` (dotted paths such as `task.name` work) and `--output json|table` to shape the output.

## CLI behavior that `--help` doesn't show

- The timer commands (`start`, `log`, `note`, `stop`) and `open` fill missing input with interactive prompts, which hang an agent. Give them complete input: an alias or `--project_id`/`--task_id`, notes through `--notes`, and a page for `open` (`hrvst open time`). `note` and `stop` also prompt when several timers are running; check first with `hrvst time-entries list --is_running true`. Resource commands such as `time-entries create` exit with an error instead.
- When `projects list` or `tasks list` returns a 403, `hrvst users project-assignments me` lists your projects with their task assignments without admin rights. Report any other 403 as the missing permission.
- "Your authentication token is either expired or invalid" means the login has lapsed, not that the sandbox blocked the call. `hrvst login` is interactive, so ask the user to run `! hrvst login`, then retry.
- When API calls fail unexpectedly, `hrvst status` checks Harvest's service health without auth. In auto mode it needs `www.harveststatus.com` in `allowed_domains`. Verified.

## Check the last time entry

```sh
hrvst time-entries list --per_page 1 --fields id,spent_date,hours,started_time,ended_time,notes,project.name,task.name --output json
```

Returns the most recent entry (newest spent_date first). Add `--user_id "$USER_ID"` to limit it to one user; get your ID from `hrvst users me --fields id`. Verified.

## Add a new task to a project

```sh
hrvst projects list --fields id,name                     # find $PROJECT_ID
hrvst tasks list --per_page 2000 --fields id,name        # check the task doesn't already exist
hrvst tasks create --name "$TASK_NAME" --billable_by_default false --fields id,name   # -> $TASK_ID
hrvst projects task-assignments create --project_id "$PROJECT_ID" --task_id "$TASK_ID" --billable false --fields id,project.name,task.name
```

Tasks are account-wide, and a task must be assigned to a project before entries can use it. Personal projects are tracked as tasks under the "Dev Learning" project. Verified.

## Change the task of a time entry

```sh
hrvst time-entries update --time_entry_id "$ENTRY_ID" --task_id "$TASK_ID" --fields id,project.name,task.name
```

The task must already be assigned to the entry's project (add `--project_id` to move projects too). Verified.

## Log a duration

```sh
hrvst log "$HOURS" --project_id "$PROJECT_ID" --task_id "$TASK_ID" --notes "$NOTES"
```
Preferred way to record a finished amount of time. It logs today only: the entry ends now and starts `$HOURS` earlier (per `src/commands/log-time.ts`). For another date or other times, use the start/end recipe below. Provided by the user; syntax checked against `--help`, not yet run.

An alias can replace `--project_id`/`--task_id`.
```sh
hrvst log "$HOURS" "$ALIAS" --notes "$NOTES"                            # e.g. hrvst log .35 skills --notes '...'
```

Aliases are stored locally by hrvst.

```sh
hrvst alias list                                                        # find an existing $ALIAS
hrvst alias create "$ALIAS" --project_id "$PROJECT_ID" --task_id "$TASK_ID"   # once per project/task pair
```

## Start a timer from a past time, or log an entry with start and end times (24-hour)

```sh
hrvst time-entries create --project_id "$PROJECT_ID" --task_id "$TASK_ID" --spent_date "$DATE" --notes "$NOTES" --fields id,is_running   # -> $ENTRY_ID
hrvst time-entries update --time_entry_id "$ENTRY_ID" --started_time "$START" --ended_time "$END" --fields id,spent_date,started_time,ended_time,hours,is_running   # omit --ended_time to keep the timer running
```

The account tracks start/end times, so `create --hours` is ignored and the entry starts as a running timer at the current time. `create` has no start/end flags; set them with `update`. Always use 24-hour times (`22:45`, `23:41`), which Harvest accepts and echoes; the user works in 24-hour time. For the current time use `date '+%H:%M'`. A 12-hour time without am/pm is read as morning, which gave a 12.93-hour entry once. After `--ended_time`, the entry stops running and its hours come from start to end. `hrvst alias list` maps an alias to `$PROJECT_ID`/`$TASK_ID`. Verified end to end, including setting both times in one `update` (it returned the right start, end and hours, with `is_running: false`).

## Stop the running timer

```sh
hrvst time-entries list --is_running true --fields id,spent_date,started_time,hours,notes,project.name,task.name --output json
hrvst stop
hrvst time-entries list --per_page 1 --fields id,started_time,ended_time,hours,is_running --output json   # confirm is_running: false
```

Check for running timers first: with exactly one, `hrvst stop` stops it without prompting and prints the stopped entry. With several, it prompts (see the general notes). A timer started before midnight keeps its original `spent_date`, and its hours run across midnight. Verified end to end.

## Note on help output

In zsh, `hrvst $cmd --help` with a multi-word `$cmd` doesn't split and prints top-level help; use `${=cmd}` or type the words.
