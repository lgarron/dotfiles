# Machines

# MOTD

function _fish_greeting_echo
    for arg in $argv
        string shorten --max $COLUMNS $arg
    end
end

# If `hostname -s` is incorrect on macOS:
#
# 1. `dscacheutil -flushcache`
# 2. Reboot
#
# Alternatively, use:
#
#     set MAC_HOSTNAME (which scutil > /dev/null && scutil --get ComputerName)
#
# https://apple.stackexchange.com/a/53042
#
# To fix a hostname (e.g. if it was changed due to conflict from multiple paths on the same network):
#
#     set FIXED_HOSTNAME Germain
#     sudo scutil --set HostName $FIXED_HOSTNAME
#     sudo scutil --set ComputerName $FIXED_HOSTNAME
#     sudo scutil --set LocalHostName $FIXED_HOSTNAME
#
# Font: https://www.npmjs.com/package/stalwart-ascii-font?activeTab=readme
function fish_greeting

    # TODO: why can't we cache these outside the function?
    set -l GERMAIN Germain germain Germain.local
    set -l PYTHAGORAS Pythagoras pythagoras Pythagoras.local Pythagoras.lan
    set -l HIPPASUS Hippasus hippasus Hippasus.local Hippasus.lan

    set -l MACHINE_NAME "$(prompt_hostname ; or true)"

    if contains $MACHINE_NAME $GERMAIN
        set_color B594E2
        echo -n -e "\r" # Clear any pending typed text (it will still be passed to the next prompt).
        _fish_greeting_echo \
            "╭──                                          ──╮" \
            "│ ╭────╮╭────╮╭────╮╭─╮  ╭─╮╭────╮╭───╮╭──╮╭─╮ │" \
            "│ │ ╭──┤│ ──┬╯│ ⊂⊃ ││  \/  ││ ⊂⊃ │╰╮ ╭╯│  ╰╮ │ │" \
            "│ │ ╰╯ ││ ──┴╮│ \ \╯│ │\/│ ││ ╭╮ │╭╯ ╰╮│ ╰╮  │ │" \
            "│ ╰────╯╰────╯╰─╯╰─╯╰─╯  ╰─╯╰─╯╰─╯╰───╯╰─╯╰──╯ │" \
            "╰──                                          ──╯"
    else if contains $MACHINE_NAME $PYTHAGORAS
        set -g _FISH_PROMPT_LCARS_HEADER_COLOR 44CCAA
        set -g _FISH_PROMPT_LCARS_TRAILER_COLOR 66AAFF
        set_color 66AAFF
        echo -n -e "\r" # Clear any pending typed text (it will still be passed to the next prompt).
        _fish_greeting_echo \
            "╭──                                                              ──╮" \
            "│  ╭────╮╭─╮ ╭─╮╭─────╮╭─╮╭─╮╭────╮╭────╮╭────╮╭────╮╭────╮╭────╮  │" \
            "│  │ ⊂⊃ ││ ╰─╯ │╰─╮ ╭─╯│ ╰╯ ││ ⊂⊃ ││ ╭──┤│ ╭╮ ││ ⊂⊃ ││ ⊂⊃ ││  ──┤  │" \
            "│  │ ╭──╯╰─╮ ╭─╯  │ │  │ ╭╮ ││ ╭╮ ││ ╰╯ ││ ╰╯ ││ \ \╯│ ╭╮ │├──  │  │" \
            "│  ╰─╯     ╰─╯    ╰─╯  ╰─╯╰─╯╰─╯╰─╯╰────╯╰────╯╰─╯╰─╯╰─╯╰─╯╰────╯  │" \
            "╰──                                                              ──╯"
    else if contains $MACHINE_NAME $HIPPASUS
        set -g _FISH_PROMPT_LCARS_HEADER_COLOR FFAAFF
        set -g _FISH_PROMPT_LCARS_TRAILER_COLOR FF8888
        set_color FF8888
        echo -n -e "\r" # Clear any pending typed text (it will still be passed to the next prompt).
        _fish_greeting_echo \
            "╭──                                                ──╮" \
            "│  ╭─╮╭─╮╭───╮╭────╮╭────╮╭────╮╭────╮╭─╮ ╭─╮╭────╮  │" \
            "│  │ ╰╯ │╰╮ ╭╯│ ⊂⊃ ││ ⊂⊃ ││ ⊂⊃ ││  ──┤│ │ │ ││  ──┤  │" \
            "│  │ ╭╮ │╭╯ ╰╮│ ╭──╯│ ╭──╯│ ╭╮ │├──  ││ ╰─╯ │├──  │  │" \
            "│  ╰─╯╰─╯╰───╯╰─╯   ╰─╯   ╰─╯╰─╯╰────╯╰─────╯╰────╯  │" \
            "╰──                                                ──╯"
    else if contains -- "dreamhost.com" (
        # `hostname -d` returns `dreamhost.com` for `iad1-shared-b8-17.dreamhost.com`.
        {command --search hostname &>/dev/null && hostname -d} || true
    )
        set -g _FISH_PROMPT_LCARS_HEADER_COLOR FFDD88
        set -g _FISH_PROMPT_LCARS_TRAILER_COLOR FFDD88
        set_color FFDD88
        echo -n -e "\r" # Clear any pending typed text (it will still be passed to the next prompt).
        _fish_greeting_echo \
            "╭───╮ ╭────╮╭────╮╭────╮╭─╮  ╭─╮╭─╮╭─╮╭────╮╭────╮╭─────╮" \
            "│ ╭╮ ││ ⊂⊃ ││ ──┬╯│ ⊂⊃ ││  \/  ││ ╰╯ ││ ╭╮ ││  ──┤╰─╮ ╭─╯" \
            "│ ╰╯ ││ \ \╯│ ──┴╮│ ╭╮ ││ │\/│ ││ ╭╮ ││ ╰╯ │├──  │  │ │  " \
            "╰───╯ ╰─╯╰─╯╰────╯╰─╯╰─╯╰─╯  ╰─╯╰─╯╰─╯╰────╯╰────╯  ╰─╯  "
    else
        function _fish_container_message
            echo -n -e "\r" # Clear any pending typed text (it will still be passed to the next prompt).
            _fish_greeting_echo \
                "╭────╮╭────╮╭──╮╭─╮╭─────╮╭────╮╭───╮╭──╮╭─╮╭────╮╭────╮" \
                "│ ╭──╯│ ╭╮ ││  ╰╮ │╰─╮ ╭─╯│ ⊂⊃ │╰╮ ╭╯│  ╰╮ ││ ──┬╯│ ⊂⊃ │" \
                "│ ╰──╮│ ╰╯ ││ ╰╮  │  │ │  │ ╭╮ │╭╯ ╰╮│ ╰╮  ││ ──┴╮│ ╷ \╯" \
                "╰────╯╰────╯╰─╯╰──╯  ╰─╯  ╰─╯╰─╯╰───╯╰─╯╰──╯╰────╯╰─╯╰─╯"

            # https://github.com/apple/container/issues/1668
            set CPU_NUMERATOR (cat /sys/fs/cgroup/cpu.max | awk "{print \$1}")
            set CPU_DENOMINATOR (cat /sys/fs/cgroup/cpu.max | awk "{print \$2}")
            printf "vCPUs: %d (CPU quota: %d%%)\n" (nproc --all) (math -- "$CPU_NUMERATOR" / "$CPU_DENOMINATOR" \* 100)
            printf "Memory: %sGiB\n" (math --scale 2 -- (awk '/MemTotal/ {print $2}' /proc/meminfo) / 1024 / 1024)
            cat $HOME/.config/fish/greeting_build_info.txt
        end

        set GREETING_TYPE ({test -e $HOME/.config/fish/greeting_type && cat $HOME/.config/fish/greeting_type} || true)
        if [ "$GREETING_TYPE" = container ]
            set -g _FISH_PROMPT_LCARS_HEADER_COLOR FF88DD
            set -g _FISH_PROMPT_LCARS_TRAILER_COLOR FF88DD
            set_color FF88DD
            _fish_container_message
        else if [ "$GREETING_TYPE" = container-minimal ]
            set -g _FISH_PROMPT_LCARS_HEADER_COLOR F2B6E1
            set -g _FISH_PROMPT_LCARS_TRAILER_COLOR F2B6E1
            set_color F2B6E1
            _fish_container_message
        else
            set -g _FISH_PROMPT_LCARS_HEADER_COLOR D0B699
            set -g _FISH_PROMPT_LCARS_TRAILER_COLOR D0B699
            echo -n "🐟 Welcome to "
            set_color --bold
            printf "%s\n" $MACHINE_NAME
        end
    end
end
