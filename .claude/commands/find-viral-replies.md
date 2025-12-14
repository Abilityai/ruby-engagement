# Find Viral Replies Command

Search for high-potential reply opportunities.

## Usage

```
/find-viral-replies
```

## Workflow

1. **Search Phase**
   - Query Twitter for each content pillar
   - Use reply-hunter sub-agent
   - Collect up to 100 tweets per pillar

2. **Score Phase**
   - Calculate opportunity score for each tweet
   - Filter out already-replied and cooldown authors
   - Sort by score descending

3. **Filter Phase**
   - Keep only quality tiers: EXCELLENT, GOOD
   - Remove expired opportunities (>48h old)
   - Limit to top 20 candidates

4. **Draft Phase**
   - Generate reply drafts for top candidates
   - Match tone to content pillar
   - Ensure value-add in each reply

5. **Queue Phase**
   - Add to reply_candidates.json
   - Set status to "pending"
   - Set expiration (48h from discovery)

## Output

Report summary:
- Tweets searched: X
- After filtering: X
- Quality EXCELLENT: X
- Quality GOOD: X
- New candidates added: X

## Search Keywords

Searches are run for:
- AI adoption, enterprise AI
- LangGraph, CrewAI, AI agents
- AI hot takes, controversial opinions
- AI startups, founders
- AI production, implementation
