#!/bin/bash
# 代码生成工具

TEMPLATE_DIR="$HOME/.clawdbot/templates"
mkdir -p "$TEMPLATE_DIR"

show_help() {
    echo "代码生成工具 v1.0"
    echo ""
    echo "使用方法:"
    echo "  $0 create <类型> <项目名>         - 创建新项目"
    echo "  $0 generate <模板> <文件名>       - 生成文件"
    echo "  $0 list                           - 列出可用模板"
    echo "  $0 template show <模板>            - 显示模板内容"
    echo "  $0 template create <模板>          - 创建新模板"
    echo ""
    echo "支持的项目类型:"
    echo "  python-flask    - Python Flask Web应用"
    echo "  python-django   - Python Django Web应用"
    echo "  python-fastapi - Python FastAPI应用"
    echo "  node-express   - Node.js Express应用"
    echo "  react          - React前端项目"
    echo "  vue            - Vue前端项目"
    echo "  java-spring    - Java Spring Boot应用"
    echo "  go-gin         - Go Gin应用"
    echo ""
    echo "示例:"
    echo "  $0 create python-flask myapi       - 创建Flask项目"
    echo "  $0 generate rest-api user.py       - 生成REST API"
    echo "  $0 list                           - 列出模板"
}

create_python_flask() {
    local project_name="$1"
    local project_dir="$project_name"

    echo "创建 Flask 项目: $project_name"

    mkdir -p "$project_dir"/{templates,static/{css,js,images},models,controllers,routes,utils,tests}

    # 创建主应用文件
    cat > "$project_dir/app.py" <<'EOF'
from flask import Flask, jsonify, request
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

@app.route('/')
def home():
    return jsonify({"message": "Welcome to the API"})

@app.route('/health')
def health():
    return jsonify({"status": "healthy"})

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
EOF

    # 创建配置文件
    cat > "$project_dir/config.py" <<'EOF'
import os

class Config:
    SECRET_KEY = os.environ.get('SECRET_KEY') or 'dev-key-123'
    DEBUG = True
EOF

    # 创建requirements.txt
    cat > "$project_dir/requirements.txt" <<'EOF'
flask>=2.3.0
flask-cors>=4.0.0
python-dotenv>=1.0.0
gunicorn>=21.2.0
EOF

    # 创建README
    cat > "$project_dir/README.md" <<EOF
# $project_name

Flask Web Application

## 安装依赖
\`\`\`bash
pip install -r requirements.txt
\`\`\`

## 运行
\`\`\`bash
python app.py
\`\`\`

## 测试
\`\`\`bash
curl http://localhost:5000/
\`\`\`
EOF

    # 创建.env文件
    cat > "$project_dir/.env" <<'EOF'
FLASK_APP=app.py
FLASK_ENV=development
SECRET_KEY=your-secret-key-here
EOF

    echo "✓ Flask项目创建完成: $project_dir/"
}

create_node_express() {
    local project_name="$1"
    local project_dir="$project_name"

    echo "创建 Express 项目: $project_name"

    mkdir -p "$project_dir"/{src/{routes,controllers,models,middleware,utils},public/{css,js,images},tests}

    # 创建package.json
    cat > "$project_dir/package.json" <<EOF
{
  "name": "$project_name",
  "version": "1.0.0",
  "description": "Express Web Application",
  "main": "src/server.js",
  "scripts": {
    "start": "node src/server.js",
    "dev": "nodemon src/server.js",
    "test": "jest"
  },
  "keywords": ["express", "api"],
  "author": "",
  "license": "ISC",
  "dependencies": {
    "express": "^4.18.0",
    "cors": "^2.8.5",
    "dotenv": "^16.3.0"
  },
  "devDependencies": {
    "nodemon": "^3.0.0",
    "jest": "^29.0.0"
  }
}
EOF

    # 创建服务器文件
    cat > "$project_dir/src/server.js" <<'EOF'
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());
app.use(express.static('public'));

app.get('/', (req, res) => {
    res.json({ message: 'Welcome to the API' });
});

app.get('/health', (req, res) => {
    res.json({ status: 'healthy' });
});

app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
EOF

    # 创建.env
    cat > "$project_dir/.env" <<'EOF'
PORT=3000
NODE_ENV=development
EOF

    # 创建README
    cat > "$project_dir/README.md" <<EOF
# $project_name

Express Web Application

## 安装依赖
\`\`\`bash
npm install
\`\`\`

## 运行
\`\`\`bash
npm start
\`\`\`

## 开发模式
\`\`\`bash
npm run dev
\`\`\`
EOF

    echo "✓ Express项目创建完成: $project_dir/"
}

create_react() {
    local project_name="$1"
    local project_dir="$project_name"

    echo "创建 React 项目: $project_name"

    # 创建基础结构
    mkdir -p "$project_dir"/{src/{components,pages,hooks,utils,services},public}

    # package.json
    cat > "$project_dir/package.json" <<EOF
{
  "name": "$project_name",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.0.0",
    "axios": "^1.4.0"
  },
  "devDependencies": {
    "react-scripts": "5.0.1"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test",
    "eject": "react-scripts eject"
  },
  "eslintConfig": {
    "extends": ["react-app"]
  },
  "browserslist": {
    "production": [">0.2%", "not dead", "not op_mini all"],
    "development": ["last 1 chrome version", "last 1 firefox version", "last 1 safari version"]
  }
}
EOF

    # public/index.html
    cat > "$project_dir/public/index.html" <<'EOF'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>React App</title>
</head>
<body>
    <div id="root"></div>
</body>
</html>
EOF

    # src/index.js
    cat > "$project_dir/src/index.js" <<'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(
    <React.StrictMode>
        <App />
    </React.StrictMode>
);
EOF

    # src/App.js
    cat > "$project_dir/src/App.js" <<'EOF'
import React from 'react';
import './App.css';

function App() {
    return (
        <div className="App">
            <h1>Welcome to React</h1>
            <p>Start editing to see magic happen!</p>
        </div>
    );
}

export default App;
EOF

    # src/App.css
    cat > "$project_dir/src/App.css" <<'EOF'
.App {
    text-align: center;
    padding: 20px;
}
EOF

    # README
    cat > "$project_dir/README.md" <<EOF
# $project_name

React Application

## 安装依赖
\`\`\`bash
npm install
\`\`\`

## 运行
\`\`\`bash
npm start
\`\`\`

## 构建
\`\`\`bash
npm run build
\`\`\`
EOF

    echo "✓ React项目创建完成: $project_dir/"
}

# 主程序
case "$1" in
    create)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi

        case "$2" in
            python-flask)
                create_python_flask "$3"
                ;;
            node-express)
                create_node_express "$3"
                ;;
            react)
                create_react "$3"
                ;;
            *)
                echo "不支持的项目类型: $2"
                echo ""
                show_help
                exit 1
                ;;
        esac
        ;;
    list)
        echo "可用的项目类型:"
        echo "  - python-flask"
        echo "  - node-express"
        echo "  - react"
        ;;
    *)
        show_help
        ;;
esac
