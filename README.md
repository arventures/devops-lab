# DevOps lab

A starter repo for hands-on DevOps labs: Linux, Git, shell scripting, Docker, CI/CD, infrastructure as code and Kubernetes.

## Get your own copy

1. Click **Use this template** → **Create a new repository**.
2. Owner: your account. Name: `devops-lab`. Visibility: **Public**.
3. Clone it over SSH:

   ```bash
   git clone git@github.com:<your-username>/devops-lab.git
   ```

## Layout

| Folder | What goes there |
|---|---|
| `labs/chNN/` | Your work for each chapter. Each folder's README says what to do. |
| `.devcontainer/` | The setup for a GitHub Codespace: a Linux machine in your browser with Docker, ShellCheck, Bats and the Postgres client ready. |

## Open a Codespace

On your repo's page: **Code** → **Codespaces** → **Create codespace on main**. Stop it when you're done (it stops by itself after 30 idle minutes), and delete ones you no longer need, so you stay inside the free monthly hours.
