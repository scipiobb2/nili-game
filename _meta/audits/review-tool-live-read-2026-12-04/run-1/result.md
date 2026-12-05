Yes, I read both files from the live project folder.

1. `design/curriculum.md`:
   > # Curriculum

2. `_meta/core-rules.md`:
   > 12. **The other model reviews each design batch and each push** (`ADR-0020`): at the close

Used `exec_command` with these read-only commands:

```bash
awk '/^#/ { print; exit }' design/curriculum.md
awk '/^12\./ { print }' _meta/core-rules.md
```

`rg` was unavailable; `awk` succeeded. Nothing changed.