---
name: add
description: "Add existing git worktrees to the session's worktree lock list, by path, by branch, by [<repo> <branch>] list, or from the wt-suggest lines of Claude's last reply. Usage: /wt:add (-p <path> | -b <branch> | -r | [<repo> <branch>, ...]) [task]."
disable-model-invocation: true
---

# wt:add

The plugin hook `hooks/wt-guard.js` added the worktrees to the lock list. It added its result to the
prompt as a `wt-guard:` line. It adds only worktrees that exist: `/wt:new` creates them.

First read `../in/SKILL.md` from this skill's base directory. Its "Arguments" bullets, "Check the
branch", "Rules" and "Report what to pull" apply here too.

## Arguments

| Option                     | Worktree                                                    |
| -------------------------- | ----------------------------------------------------------- |
| `-p`, `--path <path>`      | at `<path>`, in any repository                              |
| `-b`, `--branch <branch>`  | on `__llm/<branch>`, in the cwd's repository only           |
| `-r`, `--reply`            | each `wt-suggest:` item of your last reply                  |
| `[<repo> <branch>, ...]`   | on `__llm/<branch>` in each `<repo>` (any checkout of it)   |

```
/wt:add -b feat/x                                 ->  __llm/feat/x in the cwd's repository
/wt:add [C:/work/api feat/x, C:/work/web feat/x]  ->  __llm/feat/x in api and in web
/wt:add C:/work/api/.claude/worktrees/__llm_x     ->  refused: use -p
```

## Steps

1. Read the `wt-guard:` line. `no lock change` or `usage:`: tell the user the reason (a missing
   worktree: `/wt:new` creates it). Stop.
2. Check the branch of each new worktree (see "Check the branch" in `/wt:in`).
3. Report what the option did, with its long name: `Added 2 worktrees from my last --reply.`
4. Do the task in the locked worktrees. If there is no task, report the list and stop.

Arguments: $ARGUMENTS
