# OCI Free Tier Instance Creation (GitHub Actions)

Automated Oracle Cloud Always-Free Tier ARM instance creation using GitHub Actions. Wraps [oracle-freetier-instance-creation](https://github.com/mohankumarpaluru/oracle-freetier-instance-creation) in a scheduled workflow that retries every 10 minutes until capacity is available.

## Target Configuration

- **Shape**: VM.Standard.A1.Flex (ARM, up to 4 OCPU / 24 GB RAM)
- **OS**: Ubuntu 22.04 aarch64
- **Boot Volume**: 50 GB

## Setup

### 1. Prerequisites

- An Oracle Cloud Always-Free Tier account
- An OCI API signing key (generate in OCI Console > Identity > Users > API Keys)
- Your SSH public key for instance access

### 2. Create GitHub Repository

Push this repo to a new **public** GitHub repository (public repos get unlimited Actions minutes).

### 3. Configure GitHub Secrets

Go to **Settings > Secrets and variables > Actions > Secrets** and add:

| Secret | Description | Example |
|--------|-------------|---------|
| `OCI_USER_OCID` | Your user OCID | `ocid1.user.oc1..aaa...` |
| `OCI_FINGERPRINT` | API key fingerprint | `aa:bb:cc:...` |
| `OCI_TENANCY_OCID` | Your tenancy OCID | `ocid1.tenancy.oc1..aaa...` |
| `OCI_REGION` | OCI region identifier | `us-ashburn-1` |
| `OCI_API_PRIVATE_KEY` | Full PEM contents of your API signing key | `-----BEGIN RSA PRIVATE KEY-----\n...` |
| `SSH_PUBLIC_KEY` | Your SSH public key | `ssh-rsa AAAA...` |
| `OCT_FREE_AD` | Availability domain | `AD-1` |
| `DISPLAY_NAME` | (Optional) Instance name | `my-arm-instance` |

### 4. Create Repository Variable

Go to **Settings > Secrets and variables > Actions > Variables** and create:

| Variable | Value |
|----------|-------|
| `INSTANCE_CREATED` | `false` |

### 5. Enable the Workflow

The workflow runs automatically every 10 minutes. You can also trigger it manually from the **Actions** tab.

## How It Works

1. Every 10 minutes, the workflow checks if `INSTANCE_CREATED` is `true` — if so, it skips.
2. It clones the upstream tool (pinned to a specific commit for security).
3. Reconstructs OCI config files from GitHub secrets at runtime.
4. Runs the instance creation script with a 5-minute timeout (~4-5 attempts).
5. On success, sets `INSTANCE_CREATED=true` and disables the workflow.

## After Instance Creation

1. Check the workflow run logs in the **Actions** tab for instance details.
2. **Important**: You may need to manually assign a public IP via the OCI Console (Reserved Public IP > Assign to instance).
3. SSH into your instance: `ssh ubuntu@<public-ip>`

## Stopping the Workflow

- The workflow auto-disables on success.
- To stop manually: **Actions > Create OCI Instance > ... > Disable workflow**
- Or delete the repository.

## Security

- All secrets are stored in GitHub Actions secrets (never in code).
- The upstream tool is pinned to a specific commit SHA to prevent supply-chain attacks.
- The workflow only triggers on `schedule` and `workflow_dispatch` — fork PRs cannot access secrets.
- Shell scripts use `set +x` to prevent trace-mode from leaking secrets in logs.
