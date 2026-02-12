#!/bin/bash
# 钉钉消息发送脚本

# 检查参数
if [ $# -lt 1 ]; then
    echo "使用方法: $0 <消息内容> [消息类型]"
    echo "消息类型: text (默认) | markdown | link"
    exit 1
fi

# 从环境变量获取Webhook
WEBHOOK_URL="${DINGTALK_WEBHOOK_URL}"
if [ -z "$WEBHOOK_URL" ]; then
    echo "错误: 未设置 DINGTALK_WEBHOOK_URL 环境变量"
    exit 1
fi

# 消息内容
MESSAGE="$1"
MSG_TYPE="${2:-text}"

# 生成时间戳和签名（如果有密钥）
TIMESTAMP=$(date +%s%3N)
SECRET="${DINGTALK_SECRET}"

if [ -n "$SECRET" ]; then
    # 生成签名
    STRING_TO_SIGN="${TIMESTAMP}\n${SECRET}"
    SIGN=$(echo -ne "$STRING_TO_SIGN" | openssl dgst -sha256 -hmac "$SECRET" -binary | base64)
    SIGN=$(echo "$SIGN" | sed 's/+/%2B/g' | sed 's/\//%2F/g' | sed 's/=/%3D/g')
    WEBHOOK_URL="${WEBHOOK_URL}&timestamp=${TIMESTAMP}&sign=${SIGN}"
fi

# 构建JSON
case "$MSG_TYPE" in
    "text")
        JSON=$(cat <<EOF
{
    "msgtype": "text",
    "text": {
        "content": "${MESSAGE}"
    }
}
EOF
)
        ;;
    "markdown")
        JSON=$(cat <<EOF
{
    "msgtype": "markdown",
    "markdown": {
        "title": "通知",
        "text": "${MESSAGE}"
    }
}
EOF
)
        ;;
    "link")
        # 简单的link格式
        JSON=$(cat <<EOF
{
    "msgtype": "link",
    "link": {
        "text": "${MESSAGE}",
        "title": "查看详情",
        "picUrl": "",
        "messageUrl": "https://open.dingtalk.com"
    }
}
EOF
)
        ;;
    *)
        echo "不支持的消息类型: $MSG_TYPE"
        exit 1
        ;;
esac

# 发送请求
curl -X POST "$WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "$JSON"

echo "" # 换行
