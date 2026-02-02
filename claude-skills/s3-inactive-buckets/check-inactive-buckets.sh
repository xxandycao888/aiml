#!/bin/bash

# S3 Inactive Buckets Checker
# Lists S3 buckets that haven't been accessed in the last 180 days

set -e

# Configuration
DAYS_THRESHOLD=180
AWS_REGION="${AWS_REGION:-us-west-2}"

echo "🔍 正在分析 S3 存储桶（阈值：${DAYS_THRESHOLD} 天）..."
echo ""

# Verify AWS credentials
if ! aws sts get-caller-identity &>/dev/null; then
    echo "❌ 错误：无法验证 AWS 凭证"
    echo "请确保已配置 AWS credentials (aws configure)"
    exit 1
fi

# Get current date in seconds
current_date=$(date +%s)
results=()

# Get all buckets
echo "📋 正在获取存储桶列表..."
buckets=$(aws s3api list-buckets --query 'Buckets[].Name' --output text 2>/dev/null)

if [ -z "$buckets" ]; then
    echo "❌ 未找到任何 S3 存储桶"
    exit 0
fi

bucket_count=$(echo "$buckets" | wc -w)
echo "✓ 找到 ${bucket_count} 个存储桶，开始分析..."
echo ""

current=0
for bucket in $buckets; do
    current=$((current + 1))
    echo -ne "\r⏳ 分析进度: ${current}/${bucket_count} - ${bucket}                    "

    # Get bucket region
    region=$(aws s3api get-bucket-location --bucket "$bucket" --query 'LocationConstraint' --output text 2>/dev/null)
    if [ "$region" == "None" ] || [ -z "$region" ]; then
        region="us-east-1"
    fi

    # Get bucket ARN
    bucket_arn="arn:aws:s3:::${bucket}"

    # Try to get the last modified object in the bucket
    last_modified=$(aws s3api list-objects-v2 \
        --bucket "$bucket" \
        --region "$region" \
        --max-items 1 \
        --query 'sort_by(Contents, &LastModified)[-1].LastModified' \
        --output text 2>/dev/null || echo "")

    if [ -z "$last_modified" ] || [ "$last_modified" == "None" ]; then
        # Empty bucket or error accessing
        days_inactive="∞"
        last_access_date="空桶/无对象"
        results+=("$bucket|$bucket_arn|$days_inactive|$last_access_date")
    else
        # Convert last modified to seconds (handle both Linux and macOS date)
        if date --version &>/dev/null; then
            # GNU date (Linux)
            last_modified_seconds=$(date -d "$last_modified" +%s 2>/dev/null || echo "")
        else
            # BSD date (macOS)
            last_modified_date=$(echo "$last_modified" | cut -d'T' -f1)
            last_modified_seconds=$(date -j -f "%Y-%m-%d" "$last_modified_date" +%s 2>/dev/null || echo "")
        fi

        if [ -n "$last_modified_seconds" ]; then
            # Calculate days difference
            diff_seconds=$((current_date - last_modified_seconds))
            days_inactive=$((diff_seconds / 86400))

            # Format the date
            last_access_date=$(echo "$last_modified" | cut -d'T' -f1)

            # Check if inactive for more than threshold days
            if [ "$days_inactive" -gt "$DAYS_THRESHOLD" ]; then
                results+=("$bucket|$bucket_arn|$days_inactive|$last_access_date")
            fi
        fi
    fi
done

echo ""
echo ""

# Output results in table format
if [ ${#results[@]} -eq 0 ]; then
    echo "✅ 未发现超过 ${DAYS_THRESHOLD} 天未访问的存储桶"
    echo ""
    echo "所有存储桶都在活跃使用中。"
else
    echo "## ⚠️  长期未访问的 S3 存储桶 (>${DAYS_THRESHOLD} 天)"
    echo ""
    echo "找到 ${#results[@]} 个长期未访问的存储桶："
    echo ""
    echo "| 存储桶名称 | ARN | 未访问天数 | 最后访问日期 |"
    echo "|-----------|-----|-----------|-------------|"

    for result in "${results[@]}"; do
        IFS='|' read -r name arn days date <<< "$result"
        echo "| \`$name\` | \`$arn\` | **$days** 天 | $date |"
    done

    echo ""
    echo "💡 **建议：**"
    echo "- 考虑删除或归档这些长期未使用的存储桶以节省成本"
    echo "- 如果存储桶包含重要数据，考虑迁移到 S3 Glacier"
    echo "- 启用 S3 Storage Lens 以获得更详细的访问分析"
fi
