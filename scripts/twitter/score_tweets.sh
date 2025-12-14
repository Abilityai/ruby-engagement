#!/bin/bash
# score_tweets.sh - Calculate opportunity scores for tweets from Twitter API response
# Usage: ./score_tweets.sh <twitter_api_json_file> <state_file>

set -euo pipefail

TWITTER_JSON="$1"
STATE_FILE="${2:-/home/developer/shared-in/ruby-orchestrator/engagement/reply_state.json}"

# Content pillar keywords
PILLAR_KEYWORDS_AI_ADOPTION="adoption|resistance|enterprise ai|transformation|change management|ai barriers"
PILLAR_KEYWORDS_AGENT_PATTERNS="langgraph|crewai|autogen|agent architecture|state management|agent framework|agentic"
PILLAR_KEYWORDS_HOT_TAKES="hot take|unpopular opinion|controversial|everyone thinks|contrarian"
PILLAR_KEYWORDS_FOUNDER="startup|founder|building|scaling|fundraising|yc|bootstrapped"
PILLAR_KEYWORDS_TECHNICAL="implementation|how to build|production|deployment|architecture|technical"

# Read replied tweet IDs from state file
REPLIED_TWEETS=""
if [ -f "$STATE_FILE" ]; then
    REPLIED_TWEETS=$(jq -r '.replied_tweet_ids[]? // empty' "$STATE_FILE" 2>/dev/null | tr '\n' '|' | sed 's/|$//')
fi

# Read cooldown authors from state file
NOW=$(date '+%Y-%m-%dT%H:%M:%SZ')
COOLDOWN_AUTHORS=""
if [ -f "$STATE_FILE" ]; then
    COOLDOWN_AUTHORS=$(jq -r --arg now "$NOW" '.author_cooldowns | to_entries[] | select(.value > $now) | .key' "$STATE_FILE" 2>/dev/null | tr '\n' '|' | sed 's/|$//')
fi

# Blacklist patterns
BLACKLIST_PATTERNS="crypto scam|buy now|airdrop|giveaway|follow for follow|investment opportunity|get rich"

# Main scoring pipeline
jq --arg replied_tweets "$REPLIED_TWEETS" \
   --arg cooldown_authors "$COOLDOWN_AUTHORS" \
   --arg blacklist "$BLACKLIST_PATTERNS" \
   --arg pillar_ai_adoption "$PILLAR_KEYWORDS_AI_ADOPTION" \
   --arg pillar_agent_patterns "$PILLAR_KEYWORDS_AGENT_PATTERNS" \
   --arg pillar_hot_takes "$PILLAR_KEYWORDS_HOT_TAKES" \
   --arg pillar_founder "$PILLAR_KEYWORDS_FOUNDER" \
   --arg pillar_technical "$PILLAR_KEYWORDS_TECHNICAL" \
   '
# Combine tweet data with author data
.data as $tweets |
.includes.users as $users |
$tweets[] |
. as $tweet |
($users[] | select(.id == $tweet.author_id)) as $author |

# Skip if already replied
select(($replied_tweets | split("|") | map(select(length > 0)) | index($tweet.id)) == null) |

# Skip if author in cooldown
select(($cooldown_authors | split("|") | map(select(length > 0)) | index($author.username)) == null) |

# Skip if matches blacklist patterns
select(($tweet.text | test($blacklist; "i")) == false) |

# Skip pure retweets
select(($tweet.text | startswith("RT @")) == false) |

# Skip restricted replies
select(($tweet.reply_settings == null) or ($tweet.reply_settings == "everyone")) |

# Calculate base metrics
{
    tweet_id: $tweet.id,
    tweet_text: $tweet.text,
    tweet_url: ("https://twitter.com/" + $author.username + "/status/" + $tweet.id),
    author_username: $author.username,
    author_id: $author.id,
    author_followers: $author.public_metrics.followers_count,
    author_verified: $author.verified,
    created_at: $tweet.created_at,
    hours_old: ((now - ($tweet.created_at | sub("\\.\\d+Z$"; "Z") | fromdateiso8601)) / 3600 | floor),
    likes: $tweet.public_metrics.like_count,
    retweets: $tweet.public_metrics.retweet_count,
    replies: $tweet.public_metrics.reply_count
} |

# Skip if too old
select(.hours_old >= 0 and .hours_old < 72) |

# Calculate derived metrics
. + {
    total_engagement: (.likes + .retweets + .replies),
    viral_velocity: ((.likes + .retweets + .replies) / (if .hours_old > 0 then .hours_old else 1 end))
} |

# Calculate component scores
. + {
    viral_velocity_score: (
        if .viral_velocity >= 100 then 100
        elif .viral_velocity >= 50 then 75
        elif .viral_velocity >= 20 then 50
        elif .viral_velocity >= 10 then 25
        else 10
        end
    ),

    influence_score: (
        if .author_verified then 80 else 0 end +
        (if .author_followers > 50000 then 20 else 0 end) +
        ((.likes + .retweets) / (.author_followers + 1) * 100 | if . > 80 then 80 else . end)
    ),

    timing_score: (
        if .hours_old >= 3 and .hours_old < 12 then 100
        elif .hours_old >= 12 and .hours_old < 24 then 80
        elif .hours_old >= 24 and .hours_old < 48 then 50
        elif .hours_old < 3 then 40
        else 20
        end
    ),

    matched_pillars: [
        (if (.tweet_text | ascii_downcase | test($pillar_ai_adoption)) then "AI Adoption" else empty end),
        (if (.tweet_text | ascii_downcase | test($pillar_agent_patterns)) then "Agent Patterns" else empty end),
        (if (.tweet_text | ascii_downcase | test($pillar_hot_takes)) then "Hot Takes" else empty end),
        (if (.tweet_text | ascii_downcase | test($pillar_founder)) then "Founder" else empty end),
        (if (.tweet_text | ascii_downcase | test($pillar_technical)) then "Technical" else empty end)
    ],

    author_quality_score: (
        if .author_verified then 100
        elif .author_followers > 50000 then 80
        elif .author_followers > 10000 then 60
        elif .author_followers > 5000 then 40
        elif .author_followers > 1000 then 20
        else 10
        end
    )
} |

# Calculate pillar match score
. + {
    content_pillar_match: (
        if (.matched_pillars | length) >= 2 then 100
        elif (.matched_pillars | length) == 1 then 80
        elif (.tweet_text | ascii_downcase | test("ai|agent|llm|gpt|claude")) then 40
        else 0
        end
    )
} |

# Calculate composite opportunity score
. + {
    opportunity_score: (
        (.viral_velocity_score * 0.30) +
        (.influence_score * 0.25) +
        (.timing_score * 0.20) +
        (.content_pillar_match * 0.15) +
        (.author_quality_score * 0.10)
    )
} |

# Add quality tier
. + {
    quality_tier: (
        if .opportunity_score >= 80 then "EXCELLENT"
        elif .opportunity_score >= 60 then "GOOD"
        elif .opportunity_score >= 40 then "MODERATE"
        elif .opportunity_score >= 30 then "WEAK"
        else "POOR"
        end
    )
}
' "$TWITTER_JSON" | jq -s 'sort_by(-.opportunity_score)'
