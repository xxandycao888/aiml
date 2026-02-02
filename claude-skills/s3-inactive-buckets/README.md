# S3 Inactive Buckets Skill

这是一个 Claude Code 自定义 skill，用于识别和列出 AWS 账户中 180 天内没有访问的 S3 存储桶。

## 功能

- 自动扫描所有 S3 存储桶
- 识别超过 180 天未访问的存储桶
- 以表格形式显示结果，包括：
  - 存储桶名称
  - ARN
  - 未访问天数
  - 最后访问日期

## 使用方法

### 在 Claude Code 中使用

只需用自然语言提问，skill 会自动被调用：

```
列出长期未访问的S3存储桶
```

或者：

```
哪些S3 bucket超过180天没用过
```

```
show me unused S3 buckets
```

### 直接运行脚本

也可以直接运行分析脚本：

```bash
bash ~/.claude/skills/s3-inactive-buckets/check-inactive-buckets.sh
```

## 前置要求

1. **AWS CLI**: 已安装并配置
   ```bash
   aws --version
   aws configure
   ```

2. **AWS 权限**: 需要以下 IAM 权限
   - `s3:ListAllMyBuckets`
   - `s3:GetBucketLocation`
   - `s3:ListBucket`

3. **AWS 凭证**: 已在 `~/.bashrc` 或 AWS CLI 中配置
   ```bash
   export AWS_ACCESS_KEY_ID=your_key
   export AWS_SECRET_ACCESS_KEY=your_secret
   export AWS_REGION=us-west-2
   ```

## 输出示例

```
🔍 正在分析 S3 存储桶（阈值：180 天）...

📋 正在获取存储桶列表...
✓ 找到 5 个存储桶，开始分析...

## ⚠️  长期未访问的 S3 存储桶 (>180 天)

找到 2 个长期未访问的存储桶：

| 存储桶名称 | ARN | 未访问天数 | 最后访问日期 |
|-----------|-----|-----------|-------------|
| `old-backup-bucket` | `arn:aws:s3:::old-backup-bucket` | **245** 天 | 2024-06-02 |
| `legacy-data-bucket` | `arn:aws:s3:::legacy-data-bucket` | **∞** 天 | 空桶/无对象 |

💡 **建议：**
- 考虑删除或归档这些长期未使用的存储桶以节省成本
- 如果存储桶包含重要数据，考虑迁移到 S3 Glacier
- 启用 S3 Storage Lens 以获得更详细的访问分析
```

## 工作原理

1. 脚本使用 `aws s3api list-buckets` 列出所有存储桶
2. 对每个存储桶，使用 `aws s3api list-objects-v2` 获取最新对象的修改时间
3. 计算距今天数，筛选超过 180 天的存储桶
4. 以 Markdown 表格格式输出结果

## 注意事项

- **性能**: 如果账户中有大量存储桶，分析可能需要一些时间
- **准确性**: 此方法使用对象修改时间作为活动指标。如需更精确的访问追踪，建议启用 S3 Server Access Logging 或 S3 Storage Lens
- **区域**: 脚本会自动检测每个存储桶的区域
- **空桶**: 空存储桶会被标记为 "∞" 天未访问

## 自定义

修改脚本中的 `DAYS_THRESHOLD` 变量可以调整阈值：

```bash
# 编辑脚本文件
nano ~/.claude/skills/s3-inactive-buckets/check-inactive-buckets.sh

# 修改第 7 行
DAYS_THRESHOLD=180  # 改为您需要的天数，如 90、365 等
```

## 许可证

MIT
