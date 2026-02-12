#!/bin/bash
# 系统监控工具

show_help() {
    echo "系统监控工具 v1.0"
    echo ""
    echo "使用方法:"
    echo "  $0 overview           - 系统概览"
    echo "  $0 cpu               - CPU使用情况"
    echo "  $0 memory            - 内存使用情况"
    echo "  $0 disk              - 磁盘使用情况"
    echo "  $0 network           - 网络连接"
    echo "  $0 processes <limit> - 进程列表"
    echo "  $0 top <type> <limit> - 排序后的进程"
    echo "  $0 report            - 生成报告"
    echo "  $0 alert             - 检查警报"
    echo ""
    echo "示例:"
    echo "  $0 overview           - 显示系统总体状态"
    echo "  $0 top cpu 5         - 显示占用CPU最高的5个进程"
    echo "  $0 top memory 5      - 显示占用内存最多的5个进程"
    echo "  $0 disk              - 显示磁盘使用情况"
}

system_overview() {
    echo "=== 系统概览 ==="
    echo "系统信息:"
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo "  操作系统: $NAME $VERSION"
    fi
    echo "  内核版本: $(uname -r)"
    echo "  运行时间: $(uptime -s)"
    echo "  负载平均: $(uptime | awk -F'load average:' '{print $2}')"
    echo "  CPU核心: $(nproc)"
    
    echo ""
    echo "资源使用率:"
    echo "  CPU: $(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1"%")}"
    echo "  内存: $(free -h | grep Mem | awk '{print $3 "/" $2 " (" $3/$2*100"%)"}')"
    
    echo ""
    echo "磁盘使用率:"
    df -h | grep -E '^/dev/' | awk '{print "  " $5 "  " $6 " (" $3 "/" $2 ")"}'
    
    echo ""
    echo "进程数量: $(ps aux | wc -l)"
    echo "登录用户: $(who | wc -l)"
}

show_cpu() {
    echo "=== CPU 使用情况 ==="
    echo "CPU使用率:"
    top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print "CPU使用率: " 100 - $1 "%"}'
    
    echo ""
    echo "CPU信息:"
    if [ -f /proc/cpuinfo ]; then
        echo "  处理器型号: $(cat /proc/cpuinfo | grep 'model name' | head -1 | cut -d: -f2 | xargs)"
        echo "  CPU核心数: $(nproc)"
        echo "  CPU频率: $(lscpu | grep 'MHz' | awk '{print $NF}') MHz"
    fi
    
    echo ""
    echo "占用CPU最高的进程:"
    ps aux --sort=-%cpu | head -6 | awk '{printf "%-8s %-10s %-8s %s\n", $1, $3"%", $2, $11}'
}

show_memory() {
    echo "=== 内存使用情况 ==="
    echo "内存使用详情:"
    free -h
    
    echo ""
    echo "内存分布:"
    free -m | grep -E '^Mem|^Swap' | while read line; do
        echo "  $line"
    done
    
    echo ""
    echo "占用内存最多的进程:"
    ps aux --sort=-%mem | head -6 | awk '{printf "%-8s %-10s %-8s %s\n", $1, $4"%", $2, $11}'
}

show_disk() {
    echo "=== 磁盘使用情况 ==="
    echo "磁盘使用率:"
    df -h | grep -E '^/dev/' | while read line; do
        usage=$(echo $line | awk '{print $5}' | sed 's/%//')
        if [ $usage -gt 80 ]; then
            echo "  ⚠️  " $line
        else
            echo "    " $line
        fi
    done
    
    echo ""
    echo "大文件查找 (>100MB):"
    find / -type f -size +100M -exec ls -lh {} \; 2>/dev/null | head -10
}

show_network() {
    echo "=== 网络连接 ==="
    
    echo "网络连接统计:"
    netstat -an | awk '
    BEGIN { established = 0; listening = 0; other = 0; close_wait = 0; time_wait = 0; fin_wait = 0; }
    /ESTABLISHED/ { established++ }
    /LISTEN/ { listening++ }
    /CLOSE_WAIT/ { close_wait++ }
    /TIME_WAIT/ { time_wait++ }
    /FIN_WAIT/ { fin_wait++ }
    END { printf "ESTABLISHED: %d\nLISTEN: %d\nCLOSE_WAIT: %d\nTIME_WAIT: %d\nFIN_WAIT: %d\n", established, listening, close_wait, time_wait, fin_wait }
    '
    
    echo ""
    echo "端口使用情况:"
    netstat -tlnp | awk '{print "端口 " $4 " -> 进程 " $7}'
    
    echo ""
    echo "网络接口:"
    ip addr show | grep -E '^[0-9]+:' | while read line; do
        echo "  $line" | cut -d: -f2
    done
}

show_processes() {
    local limit="${2:-10}"
    echo "=== 进程列表 ==="
    echo "总进程数: $(ps aux | wc -l)"
    echo "显示前 $limit 个进程:"
    ps aux --sort=-%cpu | head -$(($limit + 1)) | tail -$limit | awk '{printf "%-8s %-6s %-6s %-8s %s\n", $1, $3"%", $2, $11}'
}

show_top() {
    local type="$2"
    local limit="${3:-10}"
    
    echo "=== $type 排序的进程 ==="
    
    case "$type" in
        cpu)
            ps aux --sort=-%cpu | head -$(($limit + 1)) | tail -$limit | awk '{printf "%-8s %-10s %-8s %s\n", "CPU%", "PID", "MEM%", $11}'
            ;;
        memory)
            ps aux --sort=-%mem | head -$(($limit + 1)) | tail -$limit | awk '{printf "%-8s %-10s %-8s %s\n", "MEM%", "PID", "CPU%", $11}'
            ;;
        cpu_time)
            ps aux --sort=-%cpu | head -$(($limit + 1)) | tail -$limit | awk '{printf "%-8s %-10s %-8s %s\n", "TIME", "PID", "CPU%", $11}'
            ;;
        *)
            echo "不支持排序类型: $type"
            echo "支持的类型: cpu, memory, cpu_time"
            ;;
    esac
}

generate_report() {
    echo "=== 系统报告 ==="
    report_file="/tmp/system_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "系统报告 - $(date)"
        echo "=================="
        echo ""
        
        system_overview
        echo ""
        
        show_cpu
        echo ""
        
        show_memory
        echo ""
        
        show_disk
        echo ""
        
        show_network
        echo ""
        
        echo "报告生成时间: $(date)"
    } > "$report_file"
    
    echo "报告已生成: $report_file"
    echo "报告内容:"
    cat "$report_file" | tail -20
}

check_alerts() {
    echo "=== 系统警报检查 ==="
    
    # CPU使用率检查
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
    if [ $(echo "$cpu_usage > 80" | bc -l) -eq 1 ]; then
        echo "⚠️  CPU使用率过高: ${cpu_usage}%"
    fi
    
    # 内存使用率检查
    mem_usage=$(free | grep Mem | awk '{print $3/$2*100}')
    if [ $(echo "$mem_usage > 80" | bc -l) -eq 1 ]; then
        echo "⚠️  内存使用率过高: ${mem_usage}%"
    fi
    
    # 磁盘使用率检查
    df -h | grep -E '^/dev/' | awk '{usage = $5; gsub("%", "", usage); if (usage > 80) print "⚠️  磁盘使用率过高: " $5 " on " $6}'
    
    # 警报总结
    alert_count=$(df -h | grep -E '^/dev/' | awk '{usage = $5; gsub("%", "", usage); if (usage > 80) print usage}' | wc -l)
    if [ $alert_count -eq 0 ] && [ $(echo "$cpu_usage > 80" | bc -l) -eq 0 ] && [ $(echo "$mem_usage > 80" | bc -l) -eq 0 ]; then
        echo "✅ 系统运行正常，无警报"
    fi
}

# 主程序
case "$1" in
    overview)
        system_overview
        ;;
    cpu)
        show_cpu
        ;;
    memory)
        show_memory
        ;;
    disk)
        show_disk
        ;;
    network)
        show_network
        ;;
    processes)
        show_processes "$@"
        ;;
    top)
        show_top "$@"
        ;;
    report)
        generate_report
        ;;
    alert)
        check_alerts
        ;;
    *)
        show_help
        ;;
esac