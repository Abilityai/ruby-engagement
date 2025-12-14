# Check Mentions Command

Process new mentions and comments.

## Usage

```
/check-mentions
```

## Workflow

1. **Fetch Mentions**
   - Query Metricool for recent mentions
   - Get Twitter mentions via MCP
   - Deduplicate with already-processed

2. **Prioritize**
   - High: Influencer mentions, questions
   - Medium: General mentions, comments
   - Low: Simple reactions

3. **Draft Responses**
   - Use comment-responder sub-agent
   - Generate contextual replies
   - Match Eugene's voice

4. **Queue**
   - Add to comment_queue.json
   - Set priority level
   - Status = "pending"

5. **Report**
   - New mentions found: X
   - By priority: High X, Medium X, Low X
   - Responses drafted: X

## Response Guidelines

- Acknowledge within 2 hours for high priority
- All responses should add value
- Questions get direct answers
- Positive mentions get engagement

## Platforms Checked

- Twitter mentions (@eugenevyborov)
- Twitter comments on Eugene's posts
- LinkedIn mentions (via Metricool)
