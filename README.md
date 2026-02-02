# AI/ML Resources & Claude Code Skills

这是一个包含 AI/ML 相关资源和 Claude Code 自定义 skills 的仓库。

## 📂 目录结构

- `claude-skills/` - Claude Code 自定义 skills 集合

## 🛠️ Claude Code Skills

### s3-inactive-buckets

列出 AWS 账户中 180 天内没有访问的 S3 存储桶。

**功能：**
- 自动扫描所有 S3 存储桶
- 识别超过 180 天未访问的存储桶
- 以表格形式显示详细信息（名称、ARN、未访问天数、最后访问日期）
- 提供成本优化建议

**使用方法：**
```bash
# 安装到 Claude Code
cp -r claude-skills/s3-inactive-buckets ~/.claude/skills/

# 在 Claude Code 中使用
列出长期未访问的S3存储桶
```

详细文档请查看 [claude-skills/s3-inactive-buckets/README.md](claude-skills/s3-inactive-buckets/README.md)

## 📝 许可证

MIT License
