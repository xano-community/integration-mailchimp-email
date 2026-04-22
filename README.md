# Mailchimp Integration for Xano

Manage subscribers and send email campaigns through Mailchimp directly from your Xano workflows.

## Functions

| Function | Description |
| --- | --- |
| `mailchimp_add_subscriber` | Adds or updates a subscriber in a Mailchimp audience. |
| `mailchimp_send_campaign` | Creates and sends an email campaign to a Mailchimp audience. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-mailchimp-email into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-mailchimp-email.git
   cd integration-mailchimp-email
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Log in to your Mailchimp account at mailchimp.com.
2. Navigate to Profile > Extras > API keys and generate a new API key.
3. In your Xano workspace, set the environment variable MAILCHIMP_API_KEY to your Mailchimp API key.

Environment variables used by this integration:

- `MAILCHIMP_API_KEY`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "mailchimp_add_subscriber" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `mailchimp_add_subscriber`

Creates a new subscriber or updates an existing one in a specified Mailchimp audience using their email address. Supports setting merge fields like first name and last name, and choosing subscription status. Use this to sync your app's user signups with your email marketing lists automatically.

### `mailchimp_send_campaign`

Builds a new email campaign with a subject line, preview text, and HTML content, then sends it to a specified audience. Handles both campaign creation and delivery in a single call. Ideal for triggering promotional emails, newsletters, or announcements from your Xano backend.

## License

MIT — see [LICENSE](./LICENSE).
