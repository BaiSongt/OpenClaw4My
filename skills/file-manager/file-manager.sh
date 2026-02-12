#!/bin/bash
# 智能文件管理工具

show_help() {
    echo "文件管理工具 v1.0"
    echo ""
    echo "使用方法:"
    echo "  $0 find <目录> <文件类型>      - 查找特定类型文件"
    echo "  $0 search <目录> <关键词>      - 搜索文件内容"
    echo "  $0 organize <目录> <类型>     - 整理文件"
    echo "  $0 backup <源目录> <目标目录> - 创建备份"
    echo "  $0 clean <目录> <天数>       - 清理旧文件"
    echo "  $0 large <目录> <大小(MB)>    - 查找大文件"
    echo ""
    echo "示例:"
    echo "  $0 find /home/user pdf       - 查找PDF文件"
    echo "  $0 search /home/user 重要    - 搜索包含'重要'的文件"
    echo "  $0 organize ./ images        - 整理图片文件"
    echo "  $0 backup /home/data /backup - 创建备份"
    echo "  $0 clean /tmp 30            - 清理30天前的文件"
    echo "  $0 large /home/user 100      - 查找大于100MB的文件"
}

find_files() {
    local dir="$1"
    local type="$2"

    echo "在 $dir 中查找 *.$type 文件..."
    find "$dir" -type f -name "*.$type" -print | head -20
}

search_content() {
    local dir="$1"
    local keyword="$2"

    echo "在 $dir 中搜索包含 '$keyword' 的文件..."
    grep -r -l "$keyword" "$dir" 2>/dev/null | head -20
}

organize_files() {
    local dir="$1"
    local type="$2"

    echo "整理 $dir 中的 $type 文件..."

    # 根据类型识别扩展名
    case "$type" in
        images|img)
            exts="jpg jpeg png gif webp bmp tiff"
            target_dir="images"
            ;;
        docs|document)
            exts="pdf doc docx txt md"
            target_dir="documents"
            ;;
        videos|video)
            exts="mp4 avi mkv mov wmv flv"
            target_dir="videos"
            ;;
        music|audio)
            exts="mp3 wav flac aac m4a"
            target_dir="music"
            ;;
        archives|zip)
            exts="zip tar gz rar 7z bz2"
            target_dir="archives"
            ;;
        code|scripts)
            exts="py js sh java cpp c html css json"
            target_dir="code"
            ;;
        *)
            echo "不支持的文件类型: $type"
            return 1
            ;;
    esac

    # 创建目标目录
    mkdir -p "$dir/$target_dir"

    # 移动文件
    for ext in $exts; do
        find "$dir" -maxdepth 1 -type f -name "*.$ext" -exec mv {} "$dir/$target_dir/" \;
    done

    echo "文件已整理到: $dir/$target_dir/"
}

backup_files() {
    local src="$1"
    local dst="$2"

    if [ ! -d "$src" ]; then
        echo "错误: 源目录不存在: $src"
        return 1
    fi

    echo "备份 $src 到 $dst..."
    mkdir -p "$dst"

    # 使用rsync创建备份
    rsync -av --progress "$src/" "$dst/"

    echo "备份完成！"
}

clean_old_files() {
    local dir="$1"
    local days="$2"

    if [ ! -d "$dir" ]; then
        echo "错误: 目录不存在: $dir"
        return 1
    fi

    echo "清理 $dir 中 $days 天前的文件..."

    # 查找并删除旧文件
    find "$dir" -type f -mtime +$days -print -delete

    echo "清理完成！"
}

find_large_files() {
    local dir="$1"
    local size="$2"

    echo "查找 $dir 中大于 ${size}MB 的文件..."

    find "$dir" -type f -size +${size}M -exec ls -lh {} \; | awk '{print $5, $9}'
}

# 主程序
case "$1" in
    find)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi
        find_files "$2" "$3"
        ;;
    search)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi
        search_content "$2" "$3"
        ;;
    organize)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi
        organize_files "$2" "$3"
        ;;
    backup)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi
        backup_files "$2" "$3"
        ;;
    clean)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi
        clean_old_files "$2" "$3"
        ;;
    large)
        if [ $# -lt 3 ]; then
            echo "错误: 缺少参数"
            show_help
            exit 1
        fi
        find_large_files "$2" "$3"
        ;;
    *)
        show_help
        ;;
esac
