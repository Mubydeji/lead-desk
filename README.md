# Following up sales enquiries (Lead desk)

Built with n8n. It takes in sales enquiries, scores them with an AI model and answers price questions without making prices up.

## What it does

| Workflow | Steps |
|---|---|
| Lead intake | Web form, field checks, duplicate check, company website lookup, LLM score, email approval, reply, database record |
| Error alert | Logs any failed run and emails the owner |
| Price answers | The model picks a service code. The price comes from the database, never from the model |

## How it handles problems

- A repeated lead is saved once.
- The model and database steps retry three times.
- If the model fails or sends a bad reply, the lead goes to a person.
- A draft that contains a digit or money sign is replaced with a safe template.
- No reply reaches a lead without approval.
- Lead text and website text are treated as data, not instructions.

## Set up on Windows

1. Install Node.js 24, then run `npm install -g n8n@2.50.20`.
2. Create a free Supabase project. Open SQL Editor, paste `schema.sql` and run it.
3. Create a free Gemini API key in Google AI Studio.
4. In your Google account, turn on 2-Step Verification and create an app password.
5. Copy `credentials.example.json` to `credentials.json` and fill it in. For the database, use the "Session pooler" details from Supabase. Never share or upload this file.
6. Change `you@example.com` to your email: set `OWNER` in `build.py`, then run `python build.py`.
7. In this folder, run:

```
n8n import:credentials --input=credentials.json
n8n import:workflow --separate --input=workflows
n8n publish:workflow --id=leaddeskErrors01
n8n publish:workflow --id=leaddeskIntake01
n8n publish:workflow --id=leaddeskPrices01
n8n start
```

8. Open http://localhost:5678 and create your local account.
9. Forms: http://localhost:5678/form/lead and http://localhost:5678/form/price

Approval links in the emails point to localhost, so open them on the same computer.

## Testing done

Local run on n8n 2.50.20 with a PostgreSQL 16 database, a stand-in model and a stand-in mail server:
good lead, duplicate, bad input, low score, unreadable model reply, model outage, price in a draft,
approve, decline, known price, unknown price and a database failure.

Online run on n8n Cloud with Gemini, Gmail and Supabase:
good lead with email approval, duplicate, bad input, known price, unknown price, a database failure
with its alert, and both public forms loading.

Not yet tested: Windows, and a live company website lookup.

## Limits

- Sample prices are made up.
- The forms are public and have no spam protection.
- The example database setting encrypts the connection but does not check the server certificate.
