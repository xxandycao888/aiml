---
name: s3-inactive-buckets
description: List S3 buckets with no access in the last 180 days
license: MIT
compatibility: opencode
metadata:
  audience: aws-users
  workflow: aws
---

## What I do

Analyze all S3 buckets in your AWS account and identify those that haven't been accessed in the last 180 days.
I provide a formatted table showing:
- Bucket name
- Bucket ARN
- Days since last access
- Last access date

## When to use me

Call me when the user asks about:
- "列出长期未访问的S3存储桶"
- "长期未使用的S3 bucket"
- "inactive S3 buckets"
- "unused S3 buckets"
- "S3 buckets not accessed"

## How I work

I use AWS CLI commands to:
1. List all S3 buckets using `aws s3api list-buckets`
2. For each bucket, check CloudWatch metrics to determine last access time
3. Calculate days since last access
4. Filter buckets with no access in the last 180 days
5. Format results in a markdown table

## Implementation

When invoked, execute the analysis script located in this skill's directory:

```bash
bash ~/.claude/skills/s3-inactive-buckets/check-inactive-buckets.sh
```

The script will:
1. Verify AWS credentials are configured
2. List all S3 buckets in the account
3. For each bucket, retrieve the last modified date of the most recent object
4. Calculate days since last modification
5. Filter and display buckets inactive for more than 180 days
6. Format results in a markdown table

## Output Format

Always provide results in a markdown table with these columns:
- 存储桶名称 (Bucket Name)
- ARN
- 未访问天数 (Days Inactive)
- 最后访问日期 (Last Access Date)

## Important Notes

1. **Permissions Required**: The AWS credentials must have these permissions:
   - `s3:ListAllMyBuckets`
   - `s3:GetBucketLocation`
   - `s3:ListBucket`

2. **Performance**: For accounts with many buckets or large buckets, this may take time.

3. **Accuracy**: This method uses object modification time as a proxy for bucket activity. For more accurate access tracking, recommend enabling S3 Server Access Logging or S3 Storage Lens.

4. **Region Handling**: Script automatically detects bucket regions.

## Example Interactions

User: "列出长期未访问的S3存储桶"
Agent: [Executes the analysis script and displays table]

User: "哪些S3 bucket超过180天没用过"
Agent: [Executes the analysis script and displays table]

User: "show me unused S3 buckets"
Agent: [Executes the analysis script and displays table]
