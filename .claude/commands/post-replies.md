# Post Replies Command

Post approved replies from the queue.

## Usage

```
/post-replies
```

## Workflow

1. **Load Queue**
   - Read reply_candidates.json
   - Filter for status = "approved"
   - Sort by opportunity score

2. **Validate**
   - Check tweet still exists
   - Verify not already replied
   - Confirm author not in cooldown

3. **Post**
   - Use twitter-mcp to post reply
   - Rate limit: max 5 replies per run
   - Wait 30 seconds between posts

4. **Track**
   - Update status to "posted"
   - Add to posted_replies.json
   - Set author cooldown (24h)

5. **Report**
   - Summarize posts made
   - Note any failures

## Approval Flow

Replies need status = "approved" to be posted.

Options:
1. Manual approval via UI/conversation
2. Auto-approve EXCELLENT tier (optional)
3. Batch approval via conversation

## Rate Limits

- Max 5 replies per /post-replies run
- 30 second delay between posts
- 24 hour cooldown per author
- 48 hour cooldown for influencers

## Error Handling

If post fails:
1. Log error
2. Keep status as "approved" for retry
3. Continue with next candidate
