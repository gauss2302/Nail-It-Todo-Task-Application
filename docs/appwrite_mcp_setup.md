# Appwrite backend setup (Cursor MCP + Console)

This project expects one Appwrite database with collections `users`, `subscriptions`, and `analytics_events`, plus a storage bucket for uploads. The Flutter client reads IDs from `env.example` / `.env`.

## 1. Cursor MCP (docs + API)

Per [Appwrite MCP and Cursor](https://appwrite.io/docs/tooling/mcp/cursor):

**Docs MCP** (no API key) — add to Cursor MCP settings:

```json
{
  "mcpServers": {
    "appwrite-docs": {
      "command": "npx",
      "args": ["mcp-remote", "https://mcp-for-docs.appwrite.io"]
    }
  }
}
```

**API MCP** (automates Console operations) — requires project API key:

```json
{
  "mcpServers": {
    "appwrite-api": {
      "command": "uvx",
      "args": ["mcp-server-appwrite", "--users", "--databases", "--storage", "--functions"],
      "env": {
        "APPWRITE_API_KEY": "<your-api-key>",
        "APPWRITE_PROJECT_ID": "<your-project-id>",
        "APPWRITE_ENDPOINT": "https://<region>.cloud.appwrite.io/v1"
      }
    }
  }
}
```

In Cursor Agent, example prompts you can use after the API server is connected:

- Create a database named `main` (or note the ID and set `APPWRITE_DATABASE_ID`).
- Create collections/tables: `users`, `subscriptions`, `analytics_events` with attributes listed below.
- Create bucket `user_uploads` (or align `APPWRITE_BUCKET_USER_UPLOADS`).
- Enable Auth: Email/Password; add OAuth providers Google and Apple in Auth settings (with redirect URLs / iOS URL scheme / Android intent as in Appwrite Flutter quick start).

The MCP server exposes tools dynamically; there is no fixed CLI string beyond configuring `uvx mcp-server-appwrite` with the flags you need (`--users`, `--databases`, etc.).

## 2. Suggested schema (collections)

**users** (document per Appwrite Account `$id` as document id):

- `userId` (string) — same as auth user id
- `email` (string)
- `name` (string)
- `phone` (string, optional)
- `avatarFileId` (string, optional) — Appwrite Storage file id for profile photo
- `createdAt`, `updatedAt` (datetime string ISO)

**subscriptions**:

- `userId` (string)
- `status` (string)
- `productId` (string, optional)
- `expiresAt` (datetime string, optional)
- `createdAt` (datetime string)

**analytics_events**:

- `userId` (string)
- `name` (string)
- `screen` (string, optional)
- `properties` (string JSON or object, optional)
- `createdAt` (datetime string)

Indexes: `userId` on each collection for listing by user.

**Permissions**: document-level — `Permission.read` and `Permission.update` for `Role.user(<userId>)` on each document. Grant **create** on the collection for authenticated users (Console → collection → permissions) so clients can insert rows; without collection-level create, inserts return 401.

## 3. OAuth and deep links

- **Web**: use `web/auth.html` and register the callback URL in Appwrite (see Flutter quick start).
- **Android**: replace `YOUR_PROJECT_ID` in `AndroidManifest.xml` with your real project id (`appwrite-callback-<PROJECT_ID>`).
- **iOS**: same in `Info.plist` URL scheme.

## 4. Storage bucket `user_uploads`

The app uploads profile photos to this bucket via `UserMediaRepository`. In the Console:

- Allow **file create** for authenticated users (or the role your clients use).
- Per-file permissions are set in code (`read` + `update` for `Role.user(userId)`).

Android and iOS include photo library permissions for `image_picker`. Web shows a message if gallery upload is not supported in the current build.

## 5. Functions (optional)

Add a function for subscription validation or webhooks (e.g. Stripe) via Console or CLI; call it from the app or from server-side webhooks. Templates: [Appwrite Functions](https://appwrite.io/docs/products/functions).
