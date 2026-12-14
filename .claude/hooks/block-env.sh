#!/bin/bash
# .claude/hooks/block-env.sh
# 通用拦截引擎：从同目录的 protected-files.conf 动态加载原子规则

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/protected-files.conf"

# 1. 解析命令（失败直接拦截）
CMD=$(jq -er '.tool_input.command // ""') || {
  echo "Blocked: unable to parse hook input" >&2
  exit 2
}

# 2. 检查规则清单是否存在（缺失则安全兜底拦截）
if [ ! -f "$CONFIG_FILE" ]; then
  echo "Blocked: protected-files.conf is missing" >&2
  exit 2
fi

# 3. 逐行加载原子规则并精确匹配
while IFS= read -r LINE || [ -n "$LINE" ]; do
  # 去除首尾空白
  LINE=$(echo "$LINE" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  # 跳过空行和注释行
  [[ -z "$LINE" || "$LINE" == \#* ]] && continue

  # 自动转义正则特殊字符（如 .），保证清单里只需写纯文本
  ESCAPED=$(printf '%s\n' "$LINE" | sed 's/[][\.^$*+?(){}|]/\\&/g')

  # 独立边界匹配：精确拦住目标文件，放行带前后缀的变体（如 .env.example）
  if echo "$CMD" | grep -qE "(^|[^a-zA-Z0-9._-])${ESCAPED}([^a-zA-Z0-9._-]|$)"; then
    echo "Blocked: accessing protected file '${LINE}' via shell is not allowed" >&2
    exit 2
  fi
done < "$CONFIG_FILE"

exit 0
