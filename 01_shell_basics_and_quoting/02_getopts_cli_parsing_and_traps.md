# 01.2 · `getopts` CLI Flag Parsing & `trap` Cleanup ([`getopts_template.sh`](getopts_template.sh))

## What It Means & Why We Need It
Checking `$1 == "-v"` manually breaks the moment a user passes flags in a different order (`-d -e prod` vs `-e prod -d`) or omits an argument value. Built-in **`getopts`** handles bundled flags, missing-argument errors, and positional argument extraction cleanly!

---

## 1. Visual `getopts ":e:vd"` Anatomy

```text
getopts ":e:vd" opt
         ││ │└─ 'd' : boolean flag (no value)
         ││ └── 'v' : boolean flag (no value)
         │└──── 'e:' : colon AFTER e means -e REQUIRES an argument -> stored in $OPTARG!
         └───── ':'  : leading colon enables silent error handling (`:` & `?` cases!)
...
shift $((OPTIND - 1))   ◀── Drops parsed flags so "$@" holds remaining positional args cleanly!
```

> **Pair with `trap cleanup EXIT INT TERM`:** Put `rm -rf "$tmp_dir"` inside a `cleanup()` function registered with `trap` so temporary workspaces always delete whether your script finishes normally, fails under `set -e`, or gets `Ctrl+C` interrupted!
