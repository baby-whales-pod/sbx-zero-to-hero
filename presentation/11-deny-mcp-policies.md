---
marp: true
theme: default
paginate: true
html: true
style: |
  section {
    font-size: 26px;
    padding: 60px 70px;
  }
  section.lead {
    background: #15202b;
    color: #fdfdfb;
  }
  section.lead h1 {
    color: #80bfbf;
    font-size: 52px;
    line-height: 1.15;
  }
  section.lead h2,
  section.lead h3 {
    color: #e8ebda;
    font-weight: normal;
  }
  section.lead a {
    color: #80bfbf;
  }
  h1 {
    color: #15202b;
    border-bottom: 4px solid #80bfbf;
    padding-bottom: 12px;
  }
  h2 {
    color: #0062FF;
  }
  code {
    background: #e8ebda;
    border-radius: 4px;
  }
  pre {
    font-size: 22px;
  }
  section.center {
    text-align: center;
  }
  section.center h1 {
    border: none;
    font-size: 46px;
  }
  .big {
    font-size: 40px;
    color: #4503E0;
    font-weight: bold;
  }
  footer {
    color: #15202b99;
  }
---

<!-- _paginate: false -->
# MCP Policies

### Deny the use of `context7`

In Cedar, `forbid` always wins over `permit`, so this is enough to block `context7`
even if the `permit` policies above are still present:

```cedar
forbid (principal, action == MCP::Action::"register",
        resource == MCP::Server::"context7");

forbid (principal, action == MCP::Action::"invokeTool",
        resource in MCP::Server::"context7");
```

> The other way to deny it is simply to remove the two `permit` policies:
> without a matching `permit`, the default deny applies.

Check:

```bash
sbx run claude --static-mcp context7
/mcp
```
> The `context7` server (or its tools) should not be available anymore.
