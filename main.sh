#  这是一个shell脚本框架

# ******************** 架构层********************

# ----------------- 内部变量 ------------------------
# 全局变量
# 参数数组，存放若干item，每个item包含元素：[参数名，例如：-a，--all] [是否带参数：0/1] [参数说明] [参数值，默认为“None]
params=()
# 命令数组，存放若干命令item，每个item包括：【命令说明,字符串】【必需参数，字符串,例如：“-a --b -c -sad --e”】【可选参数，字符串,例如：“-f -g -h --qwer”】【命令执行函数，函数】
commands=()
# input_params，存放输入参数,每个item为一个参数字符串,例如：“-a -b -c -d -e --add --a --help”
input_params=()

# ----------------- 内部函数 ------------------------
# ===》 参数相关函数
# 参数打印函数
# 作用：打印参数数组中的所有item
print_params() {
    echo "参数列表："
    echo "  参数名  是否带参数  参数说明  参数值"
    local index=0
    local length=${#params[@]}
    while [ $index -lt $length ]; do
        echo -n "  ${params[$index]} | ${params[$((index+1))]} | ${params[$((index+2))]} | ${params[$((index+3))]}"
        echo
        index=$((index+4))
    done
}

# 参数检查函数，判断参数是否存在
# 作用：检查参数是否存在，如果不存在，则返回0，存在返回1
# 参数：
#   $1 - 参数名
# 返回值：0/1
check_param() {
    local param_name=$1
    local index=0
    local length=${#params[@]}
    while [ $index -lt $length ]; do
        if [ "${params[$index]}" = "$param_name" ]; then
            return 0  # 参数存在
        fi
        index=$((index+4))
    done
    return 1  # 参数不存在
}

# 获取参数值函数，根据参数名查找参数值
# 作用：根据参数名查找参数值，如果参数名不存在，则返回“None”
# 参数：
#   $1 - 参数名
# 返回值：参数值字符串
find_param_value() {
    local param_name=$1
    local index=0
    local length=${#params[@]}
    while [ $index -lt $length ]; do
        if [ "${params[$index]}" = "$param_name" ]; then
            echo "${params[$((index+3))]}"
            return 0
        fi
        index=$((index+4))
    done
    echo "None"
    return 1
}

# 获取参数说明函数，根据参数名获取参数说明
# 作用：根据参数名获取参数说明，如果参数名不存在，则返回“None”
# 参数：
#   $1 - 参数名
# 返回值：参数说明字符串
find_param_description() {
    local param_name=$1
    local index=0
    local length=${#params[@]}
    while [ $index -lt $length ]; do
        if [ "${params[$index]}" = "$param_name" ]; then
            echo "${params[$((index+2))]}"
            return 0
        fi
        index=$((index+4))
    done
    echo "None"
    return 1
}

# 获取参数是否带参数函数，根据参数名获取参数是否带参数
# 作用：根据参数名获取参数是否带参数，如果参数名不存在，则返回“None”
# 参数：
#   $1 - 参数名
# 返回值：参数是否带参数（0/1）
find_param_has_value() {
    local param_name=$1
    local index=0
    local length=${#params[@]}
    while [ $index -lt $length ]; do
        if [ "${params[$index]}" = "$param_name" ]; then
            echo "${params[$((index+1))]}"
            return 0
        fi
        index=$((index+4))
    done
    echo "None"
    return 1
}

# 设置参数值函数，根据参数名设置参数值
# 作用：根据参数名设置参数值，如果参数名不存在，则返回失败
# 参数：
#   $1 - 参数名
#   $2 - 参数值
# 返回值：成功返回0，失败返回1
set_param_value() {
    local param_name=$1
    local param_value=$2
    local index=0
    local length=${#params[@]}
    while [ $index -lt $length ]; do
        if [ "${params[$index]}" = "$param_name" ]; then
            params[$((index+3))]=$param_value
            return 0
        fi
        index=$((index+4))
    done
    return 1
}

# ===》 命令相关函数
# 命令打印函数
# 作用：打印命令数组中的所有item
print_commands() {
    echo "命令列表："
    echo "  命令说明  必需参数  可选参数  命令执行函数"
    local index=0
    local length=${#commands[@]}
    while [ $index -lt $length ]; do
        echo -n "  ${commands[$index]} | ${commands[$((index+1))]} | ${commands[$((index+2))]} | ${commands[$((index+3))]}"
        echo
        index=$((index+4))
    done
}

# shell脚本参数解析函数
input_analysis() {
    # 输入参数识别
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -*)
                param_name="$1"
                # 检查参数是否存在
                if ! check_param "$param_name"; then
                    echo "错误: 参数 '$param_name' 不存在"
                    exit 1
                fi

                # 将该参数加入输入参数数组
                input_params+=("$1")

                # 获取参数是否带参数的标志
                has_value=$(find_param_has_value "$param_name")
                
                if [[ "$has_value" -eq 1 ]]; then
                    # 参数需要值
                    if [[ "$2" != -* && $# -gt 1 ]]; then
                        param_value="$2"
                        shift 2
                    else
                        echo "错误: 参数 '$param_name' 需要一个值"
                        exit 1
                    fi
                else
                    # 参数不需要值
                    param_value="None"
                    shift 1
                fi
                # 设置参数值
                set_param_value "$param_name" "$param_value"
                ;;
            *)
                echo "错误: 无效参数 '$1'，参数应以'-'或'--'开头"
                exit 1
                ;;
        esac
    done
}

# ----------------- API ------------------------
# 参数注册函数
# 作用：向参数数组中添加item
# 参数:
#   $1 - 参数名（例如：“-a“，“--all“）
#   $2 - 是否带参数（0、1）
#   $3 - 参数说明
#   $4 - 参数值（参数值字符串，可选，默认为“None”）
add_param() {
    local param_name=$1
    local has_value=$2
    local param_description=$3
    local param_value=${4:-"None"}

    # 将item添加到参数数组中
    params+=("$param_name" "$has_value" "$param_description" "$param_value")
}

# 命令注册函数
# 作用：向命令数组中添加item
# 参数:
#   $1 - 命令说明
#   $2 - 必需参数（字符串，例如：“-a --b -c -sad --e”）
#   $3 - 可选参数（字符串,例如：“-f -g -h --qwer”）
#   $4 - 命令执行函数
add_command() {
    local command_description=$1
    local required_params=$2
    local optional_params=$3
    local command_function=$4

    # 将item添加到命令数组中
    commands+=("$command_description" "$required_params" "$optional_params" "$command_function")
}

# 命令执行函数

# 单元测试函数：测试参数注册、命令注册、命令打印
test_params() {
    add_param "-a" 1 "显示所有文件"
    add_param "-l" 0 "显示详细信息"
    add_param "-d" 1 "指定目录" "None"
    add_param "-n" 0 "显示文件名"
    add_param "-r" 0 "递归显示目录"
    add_param "-h" 0 "显示帮助信息"

    add_command "显示文件列表" "-a -b -c -ssd --edrf" "-n --err -d f" "show_file_list"
    add_command "显示目录列表" "-d -e -rrrt --rtt" "-yu --ii" "show_dir_list"
    add_command "显示帮助信息" "-h -er --rty --ty --t -yu" "--op -p" "show_help"

    print_params
    print_commands

    # 测试 input_analysis 函数
    input_analysis "$@"

    print_params
}

# 调用测试函数并传递命令行参数
test_params "$@"
