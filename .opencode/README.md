# Opencode Configuration for Kubernetes Project

## Security Policy: Always Ask for Approval

This configuration ensures that the agent will **NEVER** modify, create, or delete files without explicit your approval first.

## What This Means

- **Before any file change**: I will explain what I intend to do and ask "Should I proceed?"
- **Before any system modification**: I will wait for your approval
- **You always have final control**: Your "yes", "approve", or "go ahead" is required

## How It Works

1. I analyze the problem and identify what needs to be changed
2. I present a clear plan explaining what I intend to do and why
3. I wait for your explicit approval before executing
4. Only after you say "yes"/"approve"/"go ahead" do I proceed

## Current Configuration

The `.opencode/config.json` file contains rules that enforce:
- File write operations require approval
- File edit operations require approval  
- File delete operations require approval
- System modification commands require approval
- Package installation requires approval

## Exceptions

The only "automatic" actions are:
- Reading files (for analysis)
- Running read-only commands (like `--help`, `--version`, `--syntax-check`)
- Explaining concepts or answering questions

## Your Approval is Required For

- Creating new files
- Editing existing files
- Deleting files
- Running commands that modify system state
- Installing packages
- Making infrastructure changes

When I propose changes, I'll explicitly ask: **"Should I proceed?"**

Just respond with:
- `yes` / `approve` / `go ahead` / `proceed` - to authorize
- `no` / `cancel` / `stop` - to abort

---

*This configuration file was created to enforce the security principle that you should always have final say over changes to your infrastructure code.*
