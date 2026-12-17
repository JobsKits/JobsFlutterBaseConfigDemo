#!/bin/sh
# 脚本自述：保留旧入口解释器，用随包zsh模块准备SDK网络；实际构建和依赖业务只执行一次。
# 仅作为入口子进程运行；不source用户Shell文件，不修改系统代理或持久SDK源。

# >>> Jobs terminal style protection v1 >>>
# 临时保护当前终端配色，业务进程自行管理原有退出清理。
jobs_terminal_style_run() {
    # 无法可靠保存原色时，沿用脚本已有的纯文本约定。
    jobs_terminal_style_plain() {
        PLAIN_OUTPUT=1
        NO_COLOR=1
        FORCE_COLOR=0
        CLICOLOR=0
        ANSI_COLORS_DISABLED=1
        npm_config_color=false
        export PLAIN_OUTPUT NO_COLOR FORCE_COLOR CLICOLOR ANSI_COLORS_DISABLED npm_config_color
        if "$@"; then
            jobs_style_exit_status=0
        else
            jobs_style_exit_status=$?
        fi
        exit "$jobs_style_exit_status"
    }
    if [ ! -t 0 ] || [ ! -t 1 ] || [ -z "${TERM:-}" ] ||
       [ "${TERM:-}" = dumb ] || [ "${NO_COLOR+x}" = x ] ||
       [ "${PLAIN_OUTPUT:-0}" = 1 ] || [ "${IS_SOURCETREE_RUNTIME:-0}" = 1 ] ||
       env | LC_ALL=C grep -qiE '^(SOURCETREE|SOURCE_TREE)'; then
        if "$@"; then
            jobs_style_exit_status=0
        else
            jobs_style_exit_status=$?
        fi
        exit "$jobs_style_exit_status"
    fi
    if [ -n "${TMUX:-}${STY:-}" ]; then
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_tty=$(tty 2>/dev/null) || jobs_terminal_style_plain "$@"
    if ! ps -o pgid= -o tpgid= -p "$$" 2>/dev/null |
         LC_ALL=C awk 'NF == 2 && $1 == $2 && $1 > 0 { foreground = 1 } END { exit !foreground }'; then
        jobs_terminal_style_plain "$@"
    fi
    case ${JOBS_TERMINAL_STYLE_OWNER:-} in
        ''|*[!0-9]*) ;;
        *)
            if [ "${JOBS_TERMINAL_STYLE_TTY:-}" = "$jobs_style_tty" ] &&
               kill -0 "$JOBS_TERMINAL_STYLE_OWNER" 2>/dev/null; then
                if "$@"; then
                    jobs_style_exit_status=0
                else
                    jobs_style_exit_status=$?
                fi
                exit "$jobs_style_exit_status"
            fi
            ;;
    esac
    jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || jobs_terminal_style_plain "$@"
    jobs_style_saved=''
    jobs_style_saved_rows=''
    jobs_style_applied_rows=''
    jobs_style_changed=0
    jobs_style_applied_complete=0
    jobs_style_query_active=0
    jobs_style_recovery=''
    jobs_style_exit_status=0
    jobs_style_esc=$(printf '\033')
    jobs_style_bel=$(printf '\007')
    # 只接受本次请求对应的 RGB 响应；非协议输入使本次探测失败。
    jobs_terminal_style_query() {
        jobs_style_query_key=$1
        printf '\033]%s;?\007' "$jobs_style_query_key" > /dev/tty || return 1
        jobs_style_reply=''
        for jobs_style_attempt in 1 2 3; do
            jobs_style_piece=$(dd bs=256 count=1 2>/dev/null < /dev/tty)
            jobs_style_reply=$jobs_style_reply$jobs_style_piece
            case $jobs_style_reply in
                *"$jobs_style_bel"|*"$jobs_style_esc\\") break ;;
                '') ;;
                "$jobs_style_esc"*) ;;
                *) break ;;
            esac
        done
        case $jobs_style_reply in
            "$jobs_style_esc]$jobs_style_query_key;rgb:"*"$jobs_style_bel")
                jobs_style_rgb=${jobs_style_reply#"$jobs_style_esc]$jobs_style_query_key;rgb:"}
                jobs_style_rgb=${jobs_style_rgb%"$jobs_style_bel"}
                ;;
            "$jobs_style_esc]$jobs_style_query_key;rgb:"*"$jobs_style_esc\\")
                jobs_style_rgb=${jobs_style_reply#"$jobs_style_esc]$jobs_style_query_key;rgb:"}
                jobs_style_rgb=${jobs_style_rgb%"$jobs_style_esc\\"}
                ;;
            *) return 1 ;;
        esac
        jobs_style_normalized=$(printf '%s\n' "$jobs_style_rgb" | LC_ALL=C awk -F/ '
            NF != 3 { exit 1 }
            {
                for (i = 1; i <= 3; i++) {
                    h = tolower($i)
                    if (length(h) < 1 || length(h) > 4 || h ~ /[^0-9a-f]/) exit 1
                    n = 0
                    for (j = 1; j <= length(h); j++) n = n * 16 + index("0123456789abcdef", substr(h, j, 1)) - 1
                    value[i] = int(n * 65535 / (16 ^ length(h) - 1) + 0.5)
                }
                printf "%d/%d/%d", value[1], value[2], value[3]
            }
        ') || return 1
        [ -n "$jobs_style_normalized" ]
    }
    # 查询可用不代表终端允许改色，按目标值核对实际生效结果。
    jobs_terminal_style_accepts_target() {
        jobs_style_requested_hex=''
        case $1 in
            10|12) jobs_style_requested_hex=ffffff ;;
            11) jobs_style_requested_hex=000000 ;;
            '4;'*)
                jobs_style_requested_index=0
                for jobs_style_requested_color in 000000 ff5f56 5fd787 ffd75f 5fafff d787ff 5fd7ff eeeeee 9e9e9e ff8787 87ffaf ffff87 87bfff ffafff afffff ffffff; do
                    if [ "4;$jobs_style_requested_index" = "$1" ]; then
                        jobs_style_requested_hex=$jobs_style_requested_color
                        break
                    fi
                    jobs_style_requested_index=$((jobs_style_requested_index + 1))
                done
                ;;
        esac
        [ -n "$jobs_style_requested_hex" ] || return 1
        printf '%s|%s\n' "$jobs_style_normalized" "$jobs_style_requested_hex" | LC_ALL=C awk -F'|' '
            function hexbyte(h) {
                return (index("0123456789abcdef", substr(h, 1, 1)) - 1) * 16 + index("0123456789abcdef", substr(h, 2, 1)) - 1
            }
            {
                if (split($1, actual, "/") != 3 || length($2) != 6) exit 1
                for (i = 1; i <= 3; i++) {
                    difference = actual[i] - hexbyte(substr($2, i * 2 - 1, 2)) * 257
                    if (difference < -255 || difference > 255) exit 1
                }
            }
        '
    }
    # 检测到后续改色时只恢复仍由本次保护持有的项，保留独立恢复入口。
    jobs_terminal_style_cleanup() {
        jobs_style_result=$1
        trap '' HUP INT TERM
        if [ "$jobs_style_query_active" = 1 ]; then
            stty "$jobs_style_stty" 2>/dev/null < /dev/tty || :
            jobs_style_query_active=0
        fi
        if [ "$jobs_style_changed" = 1 ]; then
            jobs_style_cleanup_ok=0
            jobs_style_conflicts=''
            jobs_style_restore_safe=''
            if [ "$jobs_style_applied_complete" = 1 ]; then
                jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || jobs_style_stty=''
                if [ -n "$jobs_style_stty" ] && stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty; then
                    jobs_style_query_active=1
                    jobs_style_cleanup_ok=1
                    while IFS='|' read -r jobs_style_key jobs_style_expected jobs_style_original; do
                        [ -n "$jobs_style_key" ] || continue
                        if ! jobs_terminal_style_query "$jobs_style_key"; then
                            jobs_style_cleanup_ok=0
                            break
                        fi
                        if [ "$jobs_style_normalized" = "$jobs_style_expected" ]; then
                            jobs_style_restore_safe=$jobs_style_restore_safe$jobs_style_original
                        else
                            jobs_style_conflicts="$jobs_style_conflicts $jobs_style_key"
                        fi
                    done <<JOBS_STYLE_APPLIED
$jobs_style_applied_rows
JOBS_STYLE_APPLIED
                    stty "$jobs_style_stty" 2>/dev/null < /dev/tty || jobs_style_cleanup_ok=0
                    jobs_style_query_active=0
                fi
            fi
            if [ "$jobs_style_cleanup_ok" = 1 ] && printf '%s\033[0m' "$jobs_style_restore_safe" > /dev/tty; then
                if [ -z "$jobs_style_conflicts" ]; then
                    rm -f "$jobs_style_recovery"
                    rmdir "${jobs_style_recovery%/*}" 2>/dev/null || :
                else
                    printf '检测到运行期间的配色变更，已保留这些项：%s\n' "$jobs_style_conflicts" >&2
                    printf '确认要覆盖后续改色时才使用恢复入口：sh "%s"\n' "$jobs_style_recovery" >&2
                    [ "$jobs_style_result" -ne 0 ] || jobs_style_result=1
                fi
            else
                printf '终端配色未能安全自动恢复；确认覆盖当前配色后可运行：sh "%s"\n' "$jobs_style_recovery" >&2
                [ "$jobs_style_result" -ne 0 ] || jobs_style_result=1
            fi
        fi
        if [ "${2:-}" = continue ]; then
            jobs_style_cleanup_status=$jobs_style_result
            return 0
        fi
        exit "$jobs_style_result"
    }
    trap 'jobs_terminal_style_cleanup "$jobs_style_exit_status"' 0
    trap 'jobs_style_exit_status=129; exit 129' HUP
    trap 'jobs_style_exit_status=130; exit 130' INT
    trap 'jobs_style_exit_status=143; exit 143' TERM
    if ! stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty; then
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_query_active=1
    jobs_style_probe_ok=1
    for jobs_style_key in 10 11 12 '4;0' '4;1' '4;2' '4;3' '4;4' '4;5' '4;6' '4;7' '4;8' '4;9' '4;10' '4;11' '4;12' '4;13' '4;14' '4;15'; do
        if ! jobs_terminal_style_query "$jobs_style_key"; then
            jobs_style_probe_ok=0
            break
        fi
        jobs_style_saved=$jobs_style_saved$jobs_style_reply
        jobs_style_saved_rows="$jobs_style_saved_rows$jobs_style_key|$jobs_style_reply
"
    done
    stty "$jobs_style_stty" 2>/dev/null < /dev/tty || { jobs_style_exit_status=1; exit 1; }
    jobs_style_query_active=0
    if [ "$jobs_style_probe_ok" != 1 ]; then
        printf '%s\n' '终端不支持完整配色保存，或启动时收到其它输入；保留原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    jobs_style_recovery_dir=$(umask 077; mktemp -d "${TMPDIR:-/tmp}/jobs-terminal-style.XXXXXX") || jobs_terminal_style_plain "$@"
    jobs_style_recovery=$jobs_style_recovery_dir/restore.sh
    if ! (umask 077; {
        printf '#!/bin/sh\n'
        printf '[ -t 0 ] && [ "$(tty)" = '\''%s'\'' ] || { printf '\''请在原终端运行恢复入口。\\n'\'' >&2; exit 1; }\n' "$jobs_style_tty"
        printf 'printf '\''本操作会覆盖此终端当前配色。确认恢复脚本启动前的配色，请输入 YES：'\'' >&2\n'
        printf 'IFS= read -r jobs_restore_choice\n[ "$jobs_restore_choice" = YES ] || exit 1\n'
        printf 'printf '\''%%s\\033[0m'\'' '\''%s'\'' > /dev/tty\n' "$jobs_style_saved"
    } > "$jobs_style_recovery"); then
        printf '%s\n' '无法保存终端配色恢复入口；保留原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    printf '正在准备本次终端临时配色；强退后恢复入口：sh "%s"\n' "$jobs_style_recovery" >&2
    jobs_style_changed=1
    printf '\033]10;#ffffff\007\033]11;#000000\007\033]12;#ffffff\007' > /dev/tty
    jobs_style_index=0
    for jobs_style_color in 000000 ff5f56 5fd787 ffd75f 5fafff d787ff 5fd7ff eeeeee 9e9e9e ff8787 87ffaf ffff87 87bfff ffafff afffff ffffff; do
        printf '\033]4;%s;#%s\007' "$jobs_style_index" "$jobs_style_color" > /dev/tty
        jobs_style_index=$((jobs_style_index + 1))
    done
    printf '\033[0m' > /dev/tty
    jobs_style_stty=$(stty -g 2>/dev/null < /dev/tty) || { jobs_style_exit_status=1; exit 1; }
    stty -echo -icanon min 0 time 1 2>/dev/null < /dev/tty || { jobs_style_exit_status=1; exit 1; }
    jobs_style_query_active=1
    jobs_style_probe_ok=1
    jobs_style_targets_ok=1
    while IFS='|' read -r jobs_style_key jobs_style_original; do
        [ -n "$jobs_style_key" ] || continue
        if ! jobs_terminal_style_query "$jobs_style_key"; then
            jobs_style_probe_ok=0
            break
        fi
        jobs_style_applied_rows="$jobs_style_applied_rows$jobs_style_key|$jobs_style_normalized|$jobs_style_original
"
        if ! jobs_terminal_style_accepts_target "$jobs_style_key"; then
            jobs_style_targets_ok=0
        fi
    done <<JOBS_STYLE_ORIGINAL
$jobs_style_saved_rows
JOBS_STYLE_ORIGINAL
    stty "$jobs_style_stty" 2>/dev/null < /dev/tty || { jobs_style_exit_status=1; exit 1; }
    jobs_style_query_active=0
    if [ "$jobs_style_probe_ok" != 1 ]; then
        printf '%s\n' '无法核实本次临时配色，已停止启动业务。' >&2
        jobs_style_exit_status=1
        exit 1
    fi
    jobs_style_applied_complete=1
    if [ "$jobs_style_targets_ok" != 1 ]; then
        jobs_terminal_style_cleanup 0 continue
        jobs_style_changed=0
        if [ "$jobs_style_cleanup_status" != 0 ]; then
            jobs_style_exit_status=1
            exit 1
        fi
        trap 'jobs_style_exit_status=129; exit 129' HUP
        trap 'jobs_style_exit_status=130; exit 130' INT
        trap 'jobs_style_exit_status=143; exit 143' TERM
        printf '%s\n' '终端未接受本次配色，已恢复原配色并使用纯文本。' >&2
        jobs_terminal_style_plain "$@"
    fi
    printf '%s\n' '本次终端已临时使用黑底白字。' >&2
    JOBS_TERMINAL_STYLE_TTY=$jobs_style_tty
    JOBS_TERMINAL_STYLE_OWNER=$$
    export JOBS_TERMINAL_STYLE_TTY JOBS_TERMINAL_STYLE_OWNER
    if "$@"; then
        jobs_style_exit_status=0
    else
        jobs_style_exit_status=$?
    fi
    exit "$jobs_style_exit_status"
}
# 仅监督直接执行的入口；被 source 时不切换配色、不重新执行业务。
jobs_terminal_style_bootstrap() {
    jobs_style_bootstrap_script=$1
    shift
    if [ -n "${ZSH_VERSION:-}" ]; then
        case ${ZSH_EVAL_CONTEXT:-} in
            *:file|*:file:*) return 0 ;;
        esac
    elif [ -n "${BASH_VERSION:-}" ] && [ "${BASH_SOURCE:-$jobs_style_bootstrap_script}" != "$jobs_style_bootstrap_script" ]; then
        return 0
    fi
    if [ "${JOBS_TERMINAL_STYLE_REEXEC:-}" = "$jobs_style_bootstrap_script" ]; then
        unset JOBS_TERMINAL_STYLE_REEXEC
        return 0
    fi
    if [ ! -t 0 ] || [ ! -t 1 ] || [ -z "${TERM:-}" ] ||
       [ "${TERM:-}" = dumb ] || [ "${NO_COLOR+x}" = x ] ||
       [ "${PLAIN_OUTPUT:-0}" = 1 ] || [ "${IS_SOURCETREE_RUNTIME:-0}" = 1 ] ||
       [ -n "${TMUX:-}${STY:-}" ] ||
       env | LC_ALL=C grep -qiE '^(SOURCETREE|SOURCE_TREE)'; then
        return 0
    fi
    case ${JOBS_TERMINAL_STYLE_OWNER:-} in
        ''|*[!0-9]*) ;;
        *)
            if kill -0 "$JOBS_TERMINAL_STYLE_OWNER" 2>/dev/null &&
               [ "${JOBS_TERMINAL_STYLE_TTY:-}" = "$(tty 2>/dev/null)" ]; then
                return 0
            fi
            ;;
    esac
    JOBS_TERMINAL_STYLE_REEXEC=$jobs_style_bootstrap_script
    export JOBS_TERMINAL_STYLE_REEXEC
    jobs_terminal_style_run /bin/sh "$jobs_style_bootstrap_script" "$@"
    jobs_style_bootstrap_result=$?
    exit "$jobs_style_bootstrap_result"
}
jobs_terminal_style_bootstrap "$0" "$@"
# <<< Jobs terminal style protection v1 <<<

# 由脚本实际位置解析同目录资源，支持整体复制到中文或空格路径。
jobs_sdk_adapter_initialize() {
    JOBS_SDK_ADAPTER_PATH=$0
    case "$JOBS_SDK_ADAPTER_PATH" in
        /*) ;;
        *) JOBS_SDK_ADAPTER_PATH=$PWD/$JOBS_SDK_ADAPTER_PATH ;;
    esac
    JOBS_SDK_ADAPTER_DIRECTORY=$(CDPATH= cd -P -- "$(dirname -- "$JOBS_SDK_ADAPTER_PATH")" && pwd) || exit 1
    JOBS_SDK_NETWORK_MODULE=$JOBS_SDK_ADAPTER_DIRECTORY/../【MacOS】FlutterSDK网络选路.zsh/【MacOS】FlutterSDK网络选路.zsh
    [ -f "$JOBS_SDK_NETWORK_MODULE" ] || { printf '%s\n' '✖ 缺少随包Flutter SDK网络模块，请保留完整Scripts目录。' >&2; exit 1; }
    # 本适配器的SDK日志始终追加，不能继承外层run_bounded的“重建日志”标记。
    export JOBS_SDK_LOG_REPLACED=0
    JOBS_SDK_NETWORK_LOG=${JOBS_FLUTTER_ROUTE_LOG:-}
    [ -n "$JOBS_SDK_NETWORK_LOG" ] || JOBS_SDK_NETWORK_LOG=$(mktemp "${TMPDIR:-/tmp/}JobsFlutterSdkNetwork.XXXXXX") || exit 1
    JOBS_SDK_TARGET_ROOT=${JOBS_FLUTTER_ROUTE_SDK_ROOT:-}
    JOBS_SDK_TARGET_VERSION=${JOBS_FLUTTER_ROUTE_VERSION:-}
    JOBS_SDK_PROJECT=
    JOBS_SDK_PROGRAM=
}
# 仅通过系统JSON解析器读取目标字段，禁止执行SDK或把FVM完整environment写到磁盘。
jobs_sdk_adapter_json() {
    /usr/bin/osascript -l JavaScript -e 'ObjC.import("Foundation"); function run(a) { const d=$.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile; const s=ObjC.unwrap($.NSString.alloc.initWithDataEncoding(d,$.NSUTF8StringEncoding)); const m=JSON.parse(s); const v=a[0]==="cache" ? m.context&&m.context.versionsCachePath : a[0]==="cask" ? (m.casks&&m.casks[0]) : (m.flutter||m.flutterSdkVersion||""); if(a[0]==="cask") { if(!v||typeof v.url!=="string"||!/^https:\/\//.test(v.url)||/[\u0000-\u001f\u007f]/.test(v.url)) throw Error("invalid Flutter cask URL"); return [v.url,String(v.version||"")].join("\t"); } if(typeof v!=="string"||/[\u0000-\u001f\u007f]/.test(v)) throw Error("invalid metadata"); return v; }' "$@"
}
# 优先使用当前工程的明确SDK声明；目录名不能充当版本信息。
jobs_sdk_adapter_project() {
    local directory=$PWD
    while :; do
        if [ -f "$directory/pubspec.yaml" ]; then
            JOBS_SDK_PROJECT=$directory
            if [ -z "$JOBS_SDK_TARGET_ROOT" ] && [ -d "$directory/.fvm/flutter_sdk" ]; then
                JOBS_SDK_TARGET_ROOT=$directory/.fvm/flutter_sdk
            fi
            if [ -z "$JOBS_SDK_TARGET_VERSION" ]; then
                if [ -f "$directory/.fvmrc" ]; then
                    JOBS_SDK_TARGET_VERSION=$(jobs_sdk_adapter_json version < "$directory/.fvmrc" 2>/dev/null) || JOBS_SDK_TARGET_VERSION=
                elif [ -f "$directory/.fvm/fvm_config.json" ]; then
                    JOBS_SDK_TARGET_VERSION=$(jobs_sdk_adapter_json version < "$directory/.fvm/fvm_config.json" 2>/dev/null) || JOBS_SDK_TARGET_VERSION=
                fi
            fi
            return 0
        fi
        [ "$directory" != / ] || return 0
        directory=$(dirname -- "$directory")
    done
}
# 解析真正的外部命令，避免调用父Shell的flutter()/dart()重载形成递归。
jobs_sdk_adapter_program() {
    case "$1" in
        */*) JOBS_SDK_PROGRAM=$1 ;;
        *) JOBS_SDK_PROGRAM=$(command -v "$1" 2>/dev/null) || return 127 ;;
    esac
    [ -x "$JOBS_SDK_PROGRAM" ] || return 127
    local link= count=0
    while [ -L "$JOBS_SDK_PROGRAM" ]; do
        count=$((count + 1)); [ "$count" -lt 40 ] || return 1
        link=$(readlink "$JOBS_SDK_PROGRAM") || return 1
        case "$link" in /*) JOBS_SDK_PROGRAM=$link ;; *) JOBS_SDK_PROGRAM=$(dirname -- "$JOBS_SDK_PROGRAM")/$link ;; esac
    done
}
# 共享本任务私有路线缓存，选择结果只在模块及实际命令子进程中生效。
jobs_sdk_adapter_route() {
    if [ "${1:-}" = --run ] || [ "${1:-}" = --flutter-upgrade ]; then
        JOBS_FLUTTER_ROUTE_CAPTURE_OUTPUT=1 /bin/zsh "$JOBS_SDK_NETWORK_MODULE" "$@"
    else
        /bin/zsh "$JOBS_SDK_NETWORK_MODULE" "$@"
    fi
}
# 当前SDK真正就绪只认engine stamp与原生Dart，不能只看SDK目录存在。
jobs_sdk_adapter_ready() {
    [ -n "$1" ] && [ -f "$1/bin/internal/engine.version" ] &&
        [ -f "$1/bin/cache/engine-dart-sdk.stamp" ] && [ -x "$1/bin/cache/dart-sdk/bin/dart" ] || return 1
    if [ -n "${FLUTTER_PREBUILT_ENGINE_VERSION:-}" ]; then
        [ "$(cat "$1/bin/cache/engine-dart-sdk.stamp")" = "$FLUTTER_PREBUILT_ENGINE_VERSION" ]
    else
        cmp -s "$1/bin/internal/engine.version" "$1/bin/cache/engine-dart-sdk.stamp"
    fi
}
# FVM缓存位置仅来自生效context；完整JSON只经过管道，不写日志或临时文件。
jobs_sdk_adapter_fvm_root() {
    local cache=
    cache=$("$1" api context --compress 2>/dev/null | jobs_sdk_adapter_json cache 2>/dev/null) || return 1
    case "$cache" in /*) ;; *) return 1 ;; esac
    case "$2" in ''|*/*|*..*) return 1 ;; esac
    [ -d "$cache/$2" ] || return 1
    JOBS_SDK_TARGET_ROOT=$cache/$2
}
# 安装SDK使用公共两阶段接口，保留原FVM源、目标版本及附加安装参数。
jobs_sdk_adapter_fvm_install() {
    local manager=$1 wanted=$2
    shift 2
    jobs_sdk_adapter_route --fvm-install 'FVM SDK获取与就绪验证' "$JOBS_SDK_NETWORK_LOG" "$manager" "$wanted" "$@"
}
# channel切换只处理原Git分支；后续upgrade再按新频道制品单独预检。
jobs_sdk_adapter_channel() {
    local sdk=$1 wanted=$2
    shift 2
    /bin/zsh -s -- "$JOBS_SDK_NETWORK_MODULE" "$JOBS_SDK_NETWORK_LOG" "$sdk" "$wanted" "$@" <<'JOBS_CHANNEL'
source "$1" || exit 1
log_file=$2
sdk=$3
wanted=$4
shift 4
[[ -n "$sdk" && "$wanted" != *$'\n'* ]] || exit 2
local_git=(/usr/bin/env -u GIT_DIR -u GIT_INDEX_FILE -u GIT_WORK_TREE -u GIT_COMMON_DIR /usr/bin/git --no-optional-locks -c core.fsmonitor=false -C "$sdk")
url="$("${local_git[@]}" remote get-url origin 2>/dev/null)" || exit 2
ref="refs/heads/$wanted"
"${local_git[@]}" check-ref-format "$ref" >/dev/null 2>&1 || exit 2
JOBS_FLUTTER_ROUTE_MODE=git JOBS_FLUTTER_ROUTE_SOURCE_URL="$url" JOBS_FLUTTER_ROUTE_GIT_REF="$ref" \
JOBS_FLUTTER_ROUTE_CAPTURE_OUTPUT=1 jobs_flutter_sdk_retry 'Flutter原Git频道切换' "$log_file" "$sdk" "$wanted" "$@"
JOBS_CHANNEL
}

# SDK就绪后才执行原业务；初始化可重试，构建、run与pub只执行一次。
jobs_sdk_adapter_flutter() {
    local program=$1 family=$2 action=$3 origin=
    shift 3
    if [ "$family" = fvm ]; then
        if [ -n "$JOBS_SDK_TARGET_VERSION" ]; then
            JOBS_SDK_TARGET_ROOT=
            jobs_sdk_adapter_fvm_root "$program" "$JOBS_SDK_TARGET_VERSION" || true
        fi
        if ! jobs_sdk_adapter_ready "$JOBS_SDK_TARGET_ROOT" && [ -n "$JOBS_SDK_TARGET_VERSION" ]; then
            jobs_sdk_adapter_fvm_install "$program" "$JOBS_SDK_TARGET_VERSION" || return $?
            jobs_sdk_adapter_fvm_root "$program" "$JOBS_SDK_TARGET_VERSION" || true
        fi
        if [ -z "$action" ]; then
            jobs_sdk_adapter_route --run 'Flutter/Dart首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter --version >/dev/null || return $?
            jobs_sdk_adapter_route --once 'Flutter命令（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter
            return $?
        fi
        case "$action" in
            --version) jobs_sdk_adapter_route --run 'Flutter/Dart首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter "$action" "$@" ;;
            precache) JOBS_FLUTTER_ROUTE_MODE=platform jobs_sdk_adapter_route --run 'Flutter平台资源' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter "$action" "$@" ;;
            channel)
                jobs_sdk_adapter_route --run '切频道前当前SDK原生Dart补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter --version >/dev/null || return $?
                if [ "$#" -gt 0 ]; then jobs_sdk_adapter_channel "$JOBS_SDK_TARGET_ROOT" "$1" "$program" flutter channel "$@"
                else jobs_sdk_adapter_route --once 'Flutter频道列表' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter channel; fi
                ;;
            upgrade)
                jobs_sdk_adapter_route --run '升级前当前SDK原生Dart补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter --version >/dev/null || return $?
                jobs_sdk_adapter_route --flutter-upgrade 'Flutter SDK升级' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" '' "$program" flutter "$action" "$@"
                ;;
            *)
                jobs_sdk_adapter_route --run 'Flutter/Dart首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter --version >/dev/null || return $?
                jobs_sdk_adapter_route --once 'Flutter业务（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter "$action" "$@"
                ;;
        esac
    else
        case "$program" in
            */bin/flutter)
                JOBS_SDK_TARGET_ROOT=$(CDPATH= cd -P -- "$(dirname -- "$program")/.." && pwd) || return 1
                JOBS_SDK_TARGET_VERSION=${JOBS_FLUTTER_ROUTE_VERSION:-}
                ;;
        esac
        if [ -z "$action" ]; then
            jobs_sdk_adapter_route --run 'Flutter/Dart首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" --version >/dev/null || return $?
            jobs_sdk_adapter_route --once 'Flutter命令（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program"
            return $?
        fi
        case "$action" in
            --version) jobs_sdk_adapter_route --run 'Flutter/Dart首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" "$action" "$@" ;;
            precache) JOBS_FLUTTER_ROUTE_MODE=platform jobs_sdk_adapter_route --run 'Flutter平台资源' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" "$action" "$@" ;;
            channel)
                jobs_sdk_adapter_route --run '切频道前当前SDK原生Dart补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" --version >/dev/null || return $?
                if [ "$#" -gt 0 ]; then jobs_sdk_adapter_channel "$JOBS_SDK_TARGET_ROOT" "$1" "$program" channel "$@"
                else jobs_sdk_adapter_route --once 'Flutter频道列表' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" channel; fi
                ;;
            upgrade)
                jobs_sdk_adapter_route --run '升级前当前SDK原生Dart补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" --version >/dev/null || return $?
                jobs_sdk_adapter_route --flutter-upgrade 'Flutter SDK升级' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" '' "$program" "$action" "$@"
                ;;
            *)
                jobs_sdk_adapter_route --run 'Flutter/Dart首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" --version >/dev/null || return $?
                jobs_sdk_adapter_route --once 'Flutter业务（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" "$action" "$@"
                ;;
        esac
    fi
}
# 私有 Brew 配置及显式空值由 Homebrew 本身解释。
jobs_sdk_adapter_public_brew() {
    /bin/zsh -s -- "$1" <<'JOBS_PUBLIC_BREW'
for key in FLUTTER_STORAGE_BASE_URL FLUTTER_REALM FLUTTER_PREBUILT_ENGINE_VERSION HOMEBREW_API_DOMAIN HOMEBREW_BOTTLE_DOMAIN HOMEBREW_ARTIFACT_DOMAIN HOMEBREW_NO_INSTALL_FROM_API HOMEBREW_CURLRC HOMEBREW_CURL_PATH HOMEBREW_CURL_SPEED_LIMIT HOMEBREW_CURL_SPEED_TIME HOMEBREW_DOCKER_REGISTRY_BASIC_AUTH_TOKEN HOMEBREW_DOCKER_REGISTRY_TOKEN HOMEBREW_BREW_GIT_REMOTE HOMEBREW_CORE_GIT_REMOTE; do
    (( ! ${+parameters[$key]} )) || exit 1
done
prefix="$("$1" --prefix 2>/dev/null)" || exit 1
[[ "$prefix" == /* ]] || exit 1
user_config="$HOME/.homebrew"
if [[ -n "${XDG_CONFIG_HOME:-}${HOMEBREW_XDG_CONFIG_HOME:-}" ]]; then
    user_config="${XDG_CONFIG_HOME:-$HOMEBREW_XDG_CONFIG_HOME}/homebrew"
fi
for cfg in /etc/homebrew/brew.env "$prefix/etc/homebrew/brew.env" "$user_config/brew.env"; do
    [[ ! -r "$cfg" ]] || ! /usr/bin/grep -Eq '^[[:space:]]*(export[[:space:]]+)?HOMEBREW_(API_DOMAIN|BOTTLE_DOMAIN|ARTIFACT_DOMAIN|NO_INSTALL_FROM_API|CURLRC|CURL_PATH|CURL_SPEED_LIMIT|CURL_SPEED_TIME|DOCKER_REGISTRY_BASIC_AUTH_TOKEN|DOCKER_REGISTRY_TOKEN|BREW_GIT_REMOTE|CORE_GIT_REMOTE)[[:space:]]*=' "$cfg" || exit 1
done
exit 0
JOBS_PUBLIC_BREW
}
jobs_sdk_adapter_brew_metadata() {
    /bin/zsh -s -- "$JOBS_SDK_NETWORK_MODULE" "$1" "$JOBS_SDK_NETWORK_LOG" "${2:---run}" "${3:-0}" <<'JOBS_BREW_METADATA'
source "$1" || exit 1
manager=$2
log_file=$3
metadata_operation=$4
api_route=''
api_routes=('')
child='' interrupted=0 result=0 attempt=1 delay=2 details='' offset=0 filtered=''
filtered="$(/usr/bin/mktemp "${TMPDIR:-/tmp/}JobsFlutterCaskMetadata.XXXXXXXX")" || exit 1
# 文件只存筛选后的URL/版本，完整Brew JSON始终只经过管道。
TRAPEXIT() { [[ -z "$child" ]] || jfs_route_stop_tree "$child"; /bin/rm -f -- "$filtered"; }
trap 'interrupted=130; [[ -z "$child" ]] || jfs_route_stop_tree "$child"' INT
trap 'interrupted=143; [[ -z "$child" ]] || jfs_route_stop_tree "$child"' TERM
trap 'interrupted=129; [[ -z "$child" ]] || jfs_route_stop_tree "$child"' HUP
while true; do
    offset=0
    [[ ! -f "$log_file" ]] || offset="$(/usr/bin/wc -c < "$log_file")"
    : > "$filtered"
    if [[ "$5" == 1 ]]; then
        jfs_route_region "$log_file"
        api_routes=('')
        if [[ "$JFS_REGION" == CN ]]; then
            api_routes=('https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api' 'https://mirrors.ustc.edu.cn/homebrew-bottles/api' '')
        fi
        api_route="${api_routes[1+(attempt-1)%${#api_routes}]}"
        if [[ -n "$api_route" ]]; then
            export HOMEBREW_API_DOMAIN="$api_route"
            jfs_route_note "$log_file" "➤ Homebrew cask 元数据镜像：$api_route"
        else
            unset HOMEBREW_API_DOMAIN
            jfs_route_note "$log_file" '➤ Homebrew cask 元数据使用官方源。'
        fi
    fi
    jfs_route_note "$log_file" "▶ Flutter cask metadata获取第${attempt}次：保留Brew原命令与既有网络配置，尚未进入SDK payload路线选择。"
    (
        setopt PIPE_FAIL
        jfs_fvm_timed /usr/bin/env HOMEBREW_NO_AUTO_UPDATE=1 "$manager" info --json=v2 --cask flutter \
            2>> "$log_file" |
          /usr/bin/osascript -l JavaScript -e 'ObjC.import("Foundation");function run(){const d=$.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile;const s=ObjC.unwrap($.NSString.alloc.initWithDataEncoding(d,$.NSUTF8StringEncoding));const m=JSON.parse(s),c=m.casks&&m.casks[0];if(!c||typeof c.url!=="string"||!/^https:\/\//.test(c.url)||/[\u0000-\u001f\u007f]/.test(c.url))throw Error("Flutter cask metadata缺少有效原始URL");return[c.url,String(c.version||""),c.token==="flutter" && c.tap==="homebrew/cask" && /^[0-9a-f]{64}$/i.test(c.sha256) ? c.sha256.toLowerCase() : "-"].join("\t");}' \
            2>> "$log_file"
        typeset -a metadata_status=("${pipestatus[@]}")
        (( metadata_status[1] == 0 )) || exit "$metadata_status[1]"
        exit "$metadata_status[2]"
    ) > "$filtered" &
    child=$!
    result=0
    wait "$child" || result=$?
    child=''
    (( interrupted==0 )) || exit "$interrupted"
    if (( result==0 )) && [[ -s "$filtered" ]]; then
        IFS= read -r details < "$filtered" || [[ -n "$details" ]] || exit 1
        printf '%s\t%s\n' "$details" "${api_route:--}"
        exit 0
    fi
    case "$result" in 126|127|129|130|131|137|143) exit "$result" ;; esac
    details="$(/usr/bin/tail -c +$((offset+1)) "$log_file" | /usr/bin/tail -c 65536)"
    if print -r -- "$details" | /usr/bin/grep -Eqi 'Permission denied|Operation not permitted|No space left|No available Cask|No Cask with this name|Cask .* (unavailable|not found|does not exist)|No formulae or casks found|No formulae found|No available formula|metadata缺少有效原始URL'; then
        (( result!=0 )) || result=1
        exit "$result"
    fi
    # API 轮换只重放只读查询。显式网络配置或本轮候选耗尽后交回外部双栈重试。
    if [[ "$5" == 1 ]] && (( attempt < ${#api_routes} )); then
        jfs_route_note "$log_file" "⚠ Flutter cask 元数据获取失败（$result），尝试下一 API 源。" "$result"
        (( attempt++ ))
        continue
    fi
    if [[ "$metadata_operation" == --once ]]; then
        jfs_route_note "$log_file" 'Download failed: Flutter cask metadata网络获取未完成，交回原双栈流程换路；未执行SDK安装。'
        (( result!=0 )) || result=1
        exit "$result"
    fi
    jfs_route_note "$log_file" "⚠ Flutter cask metadata尚未获取成功（$result），${delay}秒后重试原查询；Ctrl+C取消，未重复安装。" "$result"
    /bin/sleep "$delay" &
    child=$!
    wait "$child" || result=$?
    child=''
    (( interrupted==0 )) || exit "$interrupted"
    (( result<128 )) || exit "$result"
    (( attempt++ ))
    (( delay>=30 )) || delay=$((delay*2))
    (( delay<=30 )) || delay=30
done
JOBS_BREW_METADATA
}

# Brew下载地址与摘要仍由Brew负责；只比较真正cask URL的网络路线，不替换下载主机。
jobs_sdk_adapter_brew() (
    local brew=$1 operation=$2 metadata= url= version= route_operation=${JOBS_SDK_BREW_ROUTE_OPERATION:---run}
    shift 2
    local auto=0 sha= api=
    if jobs_sdk_adapter_public_brew "$brew"; then auto=1; fi
    metadata=$(jobs_sdk_adapter_brew_metadata "$brew" "$route_operation" "$auto") || return $?
    url=$(printf '%s\n' "$metadata" | cut -f1)
    version=$(printf '%s\n' "$metadata" | cut -f2)
    sha=$(printf '%s\n' "$metadata" | cut -f3)
    api=$(printf '%s\n' "$metadata" | cut -f4)
    if [ -n "$api" ] && [ "$api" != - ]; then export HOMEBREW_API_DOMAIN="$api"; fi
    if [ "$auto" = 1 ] && [ "$route_operation" = --run ] && [ "${#sha}" = 64 ]; then
        local arch_part=
        if [ "$(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then arch_part=arm64_; fi
        case "$url" in
            "https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_${arch_part}${version}-stable.zip")
                jobs_sdk_adapter_cache_flutter_cask "$brew" "$url" "$version" "$sha" || return $?
                HOMEBREW_NO_AUTO_UPDATE=1 "$brew" "$operation" --cask flutter "$@"
                return $? ;;
        esac
    fi
    local curl_bin=${HOMEBREW_CURL_PATH:-${JOBS_FLUTTER_ROUTE_CURL:-/usr/bin/curl}} config= prepare_once=0
    [ "$route_operation" != --once ] || prepare_once=1
    case "${HOMEBREW_CURLRC:-}" in
        /*) [ ! -f "$HOMEBREW_CURLRC" ] || config=$HOMEBREW_CURLRC ;;
    esac
    # 同一Brew curl配置同时用于小样本与实际下载；一次预检失败交回原双栈外循环。
    if [ -n "$config" ]; then
        JOBS_FLUTTER_ROUTE_CURL_CONFIG="$config" JOBS_FLUTTER_ROUTE_CURL="$curl_bin" \
        JOBS_FLUTTER_ROUTE_PREPARE_ONCE="$prepare_once" \
        JOBS_FLUTTER_ROUTE_MODE=source JOBS_FLUTTER_ROUTE_SOURCE_URL="$url" \
            jobs_sdk_adapter_route "$route_operation" 'Brew Flutter cask原始制品' "$JOBS_SDK_NETWORK_LOG" '' "$version" "$brew" "$operation" --cask flutter "$@"
    else
        JOBS_FLUTTER_ROUTE_CURL="$curl_bin" JOBS_FLUTTER_ROUTE_PREPARE_ONCE="$prepare_once" \
        JOBS_FLUTTER_ROUTE_MODE=source JOBS_FLUTTER_ROUTE_SOURCE_URL="$url" \
            jobs_sdk_adapter_route "$route_operation" 'Brew Flutter cask原始制品' "$JOBS_SDK_NETWORK_LOG" '' "$version" "$brew" "$operation" --cask flutter "$@"
    fi
)
# 只发布与 cask 匹配且已核对双重摘要的归档。硬链接避免覆盖另一下载者刚生成的文件。
jobs_sdk_adapter_cache_flutter_cask() (
    local brew=$1 url=$2 version=$3 sha=$4 cache= destination= part= name=
    cache=$("$brew" --cache) && destination=$("$brew" --cache --cask flutter) || return $?
    name=${url##*/}
    [ -n "$cache" ] && [ "${cache#/}" != "$cache" ] && [ "${destination%/*}" = "$cache/downloads" ] || return 2
    case "${destination##*/}" in *"--$name") ;; *) return 2 ;; esac
    mkdir -p -- "$cache/downloads" || return 1
    if [ ! -e "$destination" ] && [ ! -L "$destination" ]; then
        part=$(mktemp "$cache/downloads/.jobs-flutter-cask.XXXXXXXX") || return 1
        trap '/bin/rm -f -- "$part"' EXIT
        trap 'exit 130' INT
        trap 'exit 143' TERM
        jobs_sdk_adapter_official_archive "$version" "$part" "${url#https://storage.googleapis.com/}" "$sha" || return $?
        /bin/ln "$part" "$destination" 2>/dev/null || [ -f "$destination" ] || return 1
    fi
    [ -f "$destination" ] && [ ! -L "$destination" ] && [ "$(/usr/bin/shasum -a 256 "$destination" | /usr/bin/cut -d' ' -f1)" = "$sha" ] || {
        printf '%s\n' "✖ Homebrew 缓存与 Flutter cask 的 SHA-256 不符：$destination" >&2
        return 1
    }
)
# 官方SDK只下载manifest确认的精确归档；解压由原入口执行一次。
jobs_sdk_adapter_official_archive() {
    /bin/zsh -s -- "$JOBS_SDK_NETWORK_MODULE" "$JOBS_SDK_NETWORK_LOG" "$1" "$2" "${3:-}" "${4:-}" <<'JOBS_OFFICIAL_ARCHIVE'
source "$1" || exit 1
log_file=$2
wanted=$3
output=$4
cask_object=$5
cask_sha=$6
archive_root=''
[[ -z "$cask_object" ]] || archive_root="${output:h}"
previous_object=''
[[ "$output" == /* && -f "$output" ]] || exit 2
function official_archive_once() {
    local object="${JOBS_FLUTTER_ROUTE_OBJECT_PATH:-}" sha="${JOBS_FLUTTER_ROUTE_EXPECTED_SHA256:-}" result=0
    [[ -n "$object" && "$object" == flutter_infra_release/releases/* && "$sha" =~ '^[a-fA-F0-9]{64}$' ]] || { jfs_route_note "$log_file" '✖ 精确归档或SHA256缺失，未下载未验证SDK。'; return 2; }
    if [[ -n "$cask_object" && ( "$object" != "$cask_object" || "${sha:l}" != "$cask_sha" ) ]]; then
      jfs_route_note "$log_file" '✖ Flutter 发布清单与 Homebrew cask 的架构、路径或摘要不同（invalid argument）。'
      return 2
    fi
    if [[ -n "$previous_object" && "$previous_object" != "$object" ]]; then : > "$output"; fi
    previous_object="$object"
    if [[ -s "$output" ]]; then
      local cached="$(/usr/bin/shasum -a 256 "$output" | /usr/bin/awk '{print $1}')"
      [[ "$cached" != "${sha:l}" ]] || { jfs_route_note "$log_file" '✓ 本任务完整归档已通过manifest SHA256校验。'; return 0; }
      local bytes="$(/usr/bin/wc -c < "$output")"
      if [[ "${JFS_SIZE:-}" == <-> ]] && (( bytes>=JFS_SIZE )); then : > "$output"; fi
    fi
    "${JOBS_FLUTTER_ROUTE_CURL:-/usr/bin/curl}" --fail --location --connect-timeout 10 --proto '=https' --proto-redir '=https' \
      --speed-limit "${JFS_ARCHIVE_FLOOR:-131072}" --speed-time 20 --continue-at - --output "$output" \
      "${FLUTTER_STORAGE_BASE_URL:-https://storage.googleapis.com}/$object" || result=$?
    if (( result==28 )); then
      jfs_route_note "$log_file" "⚠ SDK 下载超时或连续 20 秒低于 ${JFS_ARCHIVE_FLOOR:-131072} B/s。保留可续传片段，重新测路。"
    fi
    if (( result==33 || result==36 )); then : > "$output"; return 1; fi
    (( result==0 )) || return "$result"
    local actual="$(/usr/bin/shasum -a 256 "$output" | /usr/bin/awk '{print $1}')"
    if [[ "$actual" != "${sha:l}" ]]; then
      jfs_route_note "$log_file" '⚠ SDK归档摘要不匹配，清空本任务归档后重新获取，不触碰SDK缓存。'
      : > "$output"
      return 1
    fi
    jfs_route_note "$log_file" '✓ 目标版本/架构归档已通过manifest SHA256校验。'
}
JOBS_FLUTTER_ROUTE_MODE=archive JOBS_FLUTTER_ROUTE_CAPTURE_OUTPUT=1 \
  jobs_flutter_sdk_retry '官方Flutter SDK精确归档' "$log_file" "$archive_root" "$wanted" official_archive_once
JOBS_OFFICIAL_ARCHIVE
}
# 仅支持现有FVM前置dart formula；Brew负责原供应商URL、鉴权、摘要和安装。
jobs_sdk_adapter_brew_dart() {
    local retry=$JOBS_SDK_ADAPTER_DIRECTORY/../【MacOS】SDK获取重试.zsh/【MacOS】SDK获取重试.zsh
    [ -f "$retry" ] || return 1
    /bin/zsh -s -- "$JOBS_SDK_NETWORK_MODULE" "$retry" "$JOBS_SDK_NETWORK_LOG" "$@" <<'JOBS_BREW_DART'
source "$1" || exit 1
source "$2" || exit 1
log_file=$3
manager=$4
operation=$5
shift 5
extra_args=("$@")
filtered="$(/usr/bin/mktemp "${TMPDIR:-/tmp/}JobsDartFormulaMetadata.XXXXXXXX")" || exit 1
TRAPEXIT() { /bin/rm -f -- "$filtered"; }
function dart_formula_metadata_once() {
    setopt LOCAL_OPTIONS PIPE_FAIL
    # Formula#bottle由Brew根据当前OS/arch选择兼容bottle，包含已配置的供应商域名。
    local exact=''
    exact="$(jfs_fvm_timed /usr/bin/env HOMEBREW_NO_AUTO_UPDATE=1 "$manager" ruby -e 'require "formula"; f=Formula["dart"]; b=f.bottle; puts(b ? b.url : f.stable.url)' 2>/dev/null)" || exact=''
    jfs_fvm_timed /usr/bin/env HOMEBREW_NO_AUTO_UPDATE=1 "$manager" info --json=v2 dart \
      2> >(/usr/bin/tee -a "$log_file" >&2) |
      /usr/bin/osascript -l JavaScript -e 'ObjC.import("Foundation");function run(a){const d=$.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile;const m=JSON.parse(ObjC.unwrap($.NSString.alloc.initWithDataEncoding(d,$.NSUTF8StringEncoding)));const f=m.formulae&&m.formulae[0];if(!f)throw Error("No available formula dart");let u=a[0],kind="exact";if(!/^https:\/\/[^\s]+$/.test(u)){u=f.urls&&f.urls.stable&&f.urls.stable.url||"";kind=f.bottle&&f.bottle.stable&&Object.keys(f.bottle.stable.files||{}).length?"representative":"exact";}if(!/^https:\/\/[^\s]+$/.test(u)){u="";kind="unresolved";}return[u,String(f.versions&&f.versions.stable||""),kind].join("\t");}' "$exact" > "$filtered" \
      2> >(/usr/bin/tee -a "$log_file" >&2)
}
JOBS_SDK_LOG_REPLACED=0 jobs_sdk_retry 'Dart Brew供应商metadata获取' "$log_file" dart_formula_metadata_once || exit $?
IFS=$'\t' read -r url version identity < "$filtered"
function dart_formula_install_once() {
    local result=0 prefix='' probe_result=0
    if [[ -n "$url" ]]; then
      jfs_route_note "$log_file" "▶ Dart SDK供应商原URL预检；metadata身份=$identity。"
      local JOBS_FLUTTER_ROUTE_MODE=source JOBS_FLUTTER_ROUTE_SOURCE_URL="$url" JOBS_FLUTTER_ROUTE_PREPARE_ONCE=1
      local JOBS_FLUTTER_ROUTE_CURL="${HOMEBREW_CURL_PATH:-${JOBS_FLUTTER_ROUTE_CURL:-/usr/bin/curl}}"
      local JOBS_FLUTTER_ROUTE_CURL_CONFIG="${JOBS_FLUTTER_ROUTE_CURL_CONFIG:-}"
      [[ "${HOMEBREW_CURLRC:-}" != /* || ! -f "$HOMEBREW_CURLRC" ]] || JOBS_FLUTTER_ROUTE_CURL_CONFIG="$HOMEBREW_CURLRC"
      jobs_flutter_route_prepare '' "$version" "$log_file" source || probe_result=$?
      case "$probe_result" in 129|130|137|143) return "$probe_result" ;; esac
      if (( probe_result!=0 )); then
        jfs_route_note "$log_file" 'ℹ 供应商正文预检未取得可用路线（可能需Brew原鉴权）；保留Brew原通道实际尝试，不冒称已验证payload。'
      elif [[ "$identity" != exact ]]; then
        jfs_route_note "$log_file" 'ℹ 仅验证供应商source代表对象，实际bottle仍由Brew原通道处理，不冒称已核对bottle。'
      fi
    else
      jfs_route_note "$log_file" 'ℹ 未能解析Dart实际制品URL；仅有界查询原dart-lang tap作为诊断，实际Brew获取继续重试，不假称制品路线已验证。'
      jfs_fvm_timed /usr/bin/env GIT_TERMINAL_PROMPT=0 /usr/bin/git ls-remote --exit-code https://github.com/dart-lang/homebrew-dart.git HEAD >/dev/null 2>&1 || true
    fi
    /usr/bin/env HOMEBREW_NO_AUTO_UPDATE=1 "$manager" "$operation" dart "${extra_args[@]}" 2>&1 | /usr/bin/tee -a "$log_file"
    result=${pipestatus[1]}
    (( result==0 )) || { jobs_flutter_route_invalidate; return "$result"; }
    prefix="$(jfs_fvm_timed "$manager" --prefix dart 2>/dev/null)" || return 1
    [[ "$prefix" == /* && -x "$prefix/bin/dart" ]] || { jfs_route_note "$log_file" '⚠ Brew返回0但Dart原生入口未就绪，继续获取。'; return 1; }
}
jobs_sdk_retry 'Dart SDK原供应商获取与就绪验证' "$log_file" dart_formula_install_once
JOBS_BREW_DART
}

# 仅FVM工具包属于SDK前置获取；普通Dart项目业务仍只执行一次。
jobs_sdk_adapter_dart_business() {
    local program=$1 sdk=$2
    shift 2
    if [ "${1:-}" = pub ] && [ "${2:-}" = global ] && [ "${3:-}" = activate ] && [ "${4:-}" = fvm ]; then
        local retry=$JOBS_SDK_ADAPTER_DIRECTORY/../【MacOS】SDK获取重试.zsh/【MacOS】SDK获取重试.zsh
        [ -f "$retry" ] || return 1
        /bin/zsh -s -- "$retry" "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_NETWORK_MODULE" "$program" "$@" <<'JOBS_FVM_PACKAGE'
source "$1" || exit 1
log_file=$2
source "$3" || exit 1
shift 3
# 只测公开 fvm 包，保留项目 pub 命令、已有来源（包括空值）及自定义激活参数。
fvm_pub_probe() (
    setopt PIPE_FAIL
    local base="$1" output="$2"
    "${JOBS_FLUTTER_ROUTE_CURL:-/usr/bin/curl}" -q -fsSL --proto '=https' --proto-redir '=https' \
        --connect-timeout 2 --max-time 5 --max-filesize 2097152 --speed-limit 32768 --speed-time 3 \
        --header 'Accept: application/vnd.pub.v2+json' --output "$output.json" --write-out '%{time_total}' \
        "$base/api/packages/fvm" > "$output.time" 2>/dev/null || return 1
    [[ "$(< "$output.time")" =~ '^[0-9]{1,3}([.][0-9]+)?$' ]] || return 1
    /usr/bin/ruby -rjson -e '
        doc = JSON.parse(File.read(ARGV[0]))
        item = doc.fetch("latest")
        version = item.fetch("version")
        sha = item.fetch("archive_sha256")
        abort unless doc["name"] == "fvm" && item.dig("pubspec", "name") == "fvm"
        abort unless version.match?(/\A[0-9]+\.[0-9]+\.[0-9]+(?:[-+][a-zA-Z0-9.+-]+)?\z/) && sha.match?(/\A[a-fA-F0-9]{64}\z/)
        print "#{version} #{sha.downcase}"
    ' "$output.json" > "$output.id" 2>/dev/null
)
fvm_pub_select() (
    local JFS_REGION=unknown official=https://pub.dev mirror=https://pub.flutter-io.cn
    local first='' second='' direct=999 local_mirror=999 a b='' work=''
    (( ! ${+PUB_HOSTED_URL} && $# == 5 )) || return 0
    jfs_route_region "$log_file"
    work="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/JobsFvmPub.XXXXXXXX")" || return 0
    trap '[[ "${work:t}" != JobsFvmPub.* ]] || /bin/rm -r -- "$work"' EXIT
    fvm_pub_probe "$official" "$work/official" & a=$!
    if [[ "$JFS_REGION" == CN ]]; then
        fvm_pub_probe "$mirror" "$work/mirror" & b=$!
    fi
    wait "$a" 2>/dev/null && direct="$(< "$work/official.time")"
    [[ -n "$b" ]] && wait "$b" 2>/dev/null && local_mirror="$(< "$work/mirror.time")"
    if (( direct < 999 && local_mirror < 999 )) && ! /usr/bin/cmp -s "$work/official.id" "$work/mirror.id"; then
        jfs_route_note "$log_file" '⚠ FVM 镜像的版本或归档 SHA-256 与官方不一致，本轮沿用官方。'
        local_mirror=999
    fi
    (( direct < 999 )) && first="$official"
    if (( local_mirror < 999 )); then
        if (( local_mirror < 3 || local_mirror < direct )); then
            second="$first"; first="$mirror"
        else
            second="$mirror"
        fi
    fi
    [[ -n "$first" ]] || { jfs_route_note "$log_file" '⚠ FVM 包元数据暂无可核验路线，沿用 Dart 默认源和本地缓存。'; return 0; }
    if [[ -n "$second" ]] && (( ${attempt:-1} % 2 == 0 )); then first="$second"; fi
    jfs_route_note "$log_file" "➤ FVM 全局包使用 $first，仅作用于本次 Dart 进程。"
    print -r -- "$first"
)
function fvm_package_once() {
    local selected=''
    selected="$(fvm_pub_select "$@")" || return $?
    [[ -z "$selected" ]] || local -x PUB_HOSTED_URL="$selected"
    "$@" 2>&1 | /usr/bin/tee -a "$log_file"
    local result=${pipestatus[1]}
    (( result==0 )) || return "$result"
    [[ -x "${PUB_CACHE:-$HOME/.pub-cache}/bin/fvm" ]] || { print -r -- '⚠ FVM工具包返回0但原缓存执行入口缺失，继续获取。' | /usr/bin/tee -a "$log_file" >&2; return 1; }
}
jobs_sdk_retry 'FVM前置工具包获取' "$log_file" fvm_package_once "$@"
JOBS_FVM_PACKAGE
    elif [ -n "$sdk" ]; then
        jobs_sdk_adapter_route --once 'Dart命令（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$sdk" '' "$program" "$@"
    else
        "$program" "$@"
    fi
}

# 仅分派实际SDK获取，普通命令保持原参数和一次执行语义。
jobs_sdk_adapter_dispatch() {
    [ "$#" -gt 0 ] || return 2
    case "$1" in
        --releases)
            jobs_sdk_adapter_route --releases "$JOBS_SDK_NETWORK_LOG"
            return $?
            ;;
        --official-archive) shift; jobs_sdk_adapter_official_archive "$@"; return $? ;;
        --brew-dart) shift; jobs_sdk_adapter_brew_dart "$@"; return $? ;;
        --brew-cask|--brew-cask-once)
            [ "$1" != --brew-cask-once ] || JOBS_SDK_BREW_ROUTE_OPERATION=--once
            shift
            jobs_sdk_adapter_brew "$@"
            return $?
            ;;
    esac
    jobs_sdk_adapter_project
    jobs_sdk_adapter_program "$1" || return $?
    local program=$JOBS_SDK_PROGRAM family=${1##*/} action=${2:-}
    shift
    if [ "$family" = fvm ]; then
        jobs_sdk_adapter_route --fvm-runtime 'FVM外部Dart运行时检查' "$JOBS_SDK_NETWORK_LOG" "$program" || return $?
    fi
    case "$family:$action" in
        fvm:install)
            shift
            [ "$#" -gt 0 ] || return 2
            local wanted=$1
            shift
            jobs_sdk_adapter_fvm_install "$program" "$wanted" "$@"
            ;;
        fvm:use)
            shift
            [ "$#" -gt 0 ] || return 2
            local wanted=$1
            shift
            JOBS_SDK_TARGET_ROOT=
            jobs_sdk_adapter_fvm_root "$program" "$wanted" || true
            if ! jobs_sdk_adapter_ready "$JOBS_SDK_TARGET_ROOT"; then
                jobs_sdk_adapter_fvm_install "$program" "$wanted" || return $?
                jobs_sdk_adapter_fvm_root "$program" "$wanted" || true
            fi
            jobs_sdk_adapter_route --once 'FVM项目绑定（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$wanted" "$program" use "$wanted" "$@"
            ;;
        fvm:releases)
            shift
            jobs_sdk_adapter_route --releases "$JOBS_SDK_NETWORK_LOG" "$program" releases "$@"
            ;;
        fvm:dart)
            shift
            if [ -n "$JOBS_SDK_TARGET_VERSION" ]; then
                JOBS_SDK_TARGET_ROOT=
                jobs_sdk_adapter_fvm_root "$program" "$JOBS_SDK_TARGET_VERSION" || true
            fi
            if ! jobs_sdk_adapter_ready "$JOBS_SDK_TARGET_ROOT" && [ -n "$JOBS_SDK_TARGET_VERSION" ]; then
                jobs_sdk_adapter_fvm_install "$program" "$JOBS_SDK_TARGET_VERSION" || return $?
                jobs_sdk_adapter_fvm_root "$program" "$JOBS_SDK_TARGET_VERSION" || true
            fi
            jobs_sdk_adapter_route --run 'Dart所属Flutter SDK首次补齐' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" flutter --version >/dev/null || return $?
            jobs_sdk_adapter_route --once 'FVM Dart命令（仅一次）' "$JOBS_SDK_NETWORK_LOG" "$JOBS_SDK_TARGET_ROOT" "$JOBS_SDK_TARGET_VERSION" "$program" dart "$@"
            ;;
        fvm:flutter)
            shift
            action=${1:-}
            [ "$#" -eq 0 ] || shift
            jobs_sdk_adapter_flutter "$program" fvm "$action" "$@"
            ;;
        flutter:*)
            [ "$#" -eq 0 ] || shift
            jobs_sdk_adapter_flutter "$program" direct "$action" "$@"
            ;;
        dart:*)
            local sdk=
            sdk=$(CDPATH= cd -P -- "$(dirname -- "$program")/.." && pwd) || return 1
            if [ -f "$sdk/bin/internal/update_dart_sdk.sh" ]; then
                JOBS_SDK_TARGET_ROOT=$sdk
                jobs_sdk_adapter_route --run 'Dart所属Flutter SDK首次补齐' "$JOBS_SDK_NETWORK_LOG" "$sdk" '' "$sdk/bin/flutter" --version >/dev/null || return $?
                jobs_sdk_adapter_dart_business "$program" "$sdk" "$@"
            else
                jobs_sdk_adapter_dart_business "$program" '' "$@"
            fi
            ;;
        *) "$program" "$@" ;;
    esac
}
# 统一编排私有资源定位与SDK命令分派。
main() {
    jobs_sdk_adapter_initialize # 确认后的SDK调用才解析随包资源和日志。
    jobs_sdk_adapter_dispatch "$@" # SDK获取持续重试，原业务只执行一次。
}
main "$@"
