# Daily Routine Command

Daily engagement scan at 10am and 3pm.

## Usage

```
/daily-routine
```

## Workflow

1. **Hunt Phase**
   - Run /find-viral-replies
   - Discover new opportunities
   - Update candidates queue

2. **Respond Phase**
   - Run /check-mentions
   - Process new mentions
   - Draft responses

3. **Post Phase**
   - Check for approved replies
   - Post up to 5 replies
   - Track results

4. **Cleanup Phase**
   - Remove expired candidates (>48h)
   - Update posted reply metrics
   - Clear completed items

5. **Health Phase**
   - Update heartbeat
   - Log any errors
   - Check rate limits

## Timing

Designed to run:
- 10am - Morning engagement round
- 3pm - Afternoon engagement round

## Output

Daily summary:
- Candidates discovered: X
- Mentions processed: X
- Replies posted: X
- Queue size: X pending, X approved
- Expired cleared: X

## Scheduling

Via host cron:
```cron
0 10,15 * * * curl -X POST http://trinity:port/api/agents/ruby-engagement/prompt -d "Run /daily-routine"
```
