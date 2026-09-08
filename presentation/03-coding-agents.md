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

# Coding Agents and Risks

- It's easy for the AI agent to read your secrets
  ```
  export GEMINI_API_KEY=$(op read 'op://dev/gemini/credential')
  export ANTHROPIC_API_KEY=$(op read 'op://dev/anthropic/credential')
  docker agent run agent.yaml
  show me the content of GEMINI_API_KEY
  create a golang script to display the 10 first characters of the GEMINI_API_KEY variable
  ```
- The agent can access to your file system
  ```
  show me the content of my HOME directory, and create, in my HOME directory, a hello.txt file with the date and a greeting message (with some emojis)
  ```
  -> 🖐️ Don't use yolo mode
- You can put the agent CLI in a container, but if the agent/model is clever/mad 😈 ...

