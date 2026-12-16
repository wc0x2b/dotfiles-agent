function nmaki --description 'Run maki in the maki nono sandbox'
    argparse --name nmaki h/help 'profile=' 'mode=' 'rules=' -- $argv
    or return

    if set -q _flag_help
        echo 'usage: nmaki [--profile=local|frontier] [--mode=auto|ask] [--rules=FILE] [-- MAKI_ARGS...]'
        echo 'Runs maki in the maki nono profile, with access to the current directory.'
        echo 'Each option sets the init.lua variable of the same name. If you do not give'
        echo 'an option, init.lua uses its default. The arguments after -- go to maki.'
        return
    end

    # init.lua takes each value that is not "local" as frontier, so a typo
    # would silently give the frontier settings.
    if set -q _flag_profile
        if not contains -- $_flag_profile local frontier
            echo "nmaki: --profile=$_flag_profile is not known: use local or frontier" >&2
            return 2
        end
        set -fx MAKI_PROFILE $_flag_profile
    end

    if set -q _flag_mode
        if not contains -- $_flag_mode auto ask
            echo "nmaki: --mode=$_flag_mode is not known: use auto or ask" >&2
            return 2
        end
        set -fx MAKI_MODE $_flag_mode
    end

    set -l nono_args
    if set -q _flag_rules
        # fish does not expand a ~ after "--rules=".
        set -l rules (string replace -r '^~(?=/|$)' $HOME -- $_flag_rules)
        if not test -r "$rules"
            echo "nmaki: cannot read the rules file $rules" >&2
            return 2
        end
        # Resolve the links, because the sandbox grants the file that a link
        # points to, and maki must read the file at the same path.
        set rules (path resolve -- $rules)
        set -fx MAKI_RULES $rules
        # The rules file can be outside of each path that the profile grants.
        set nono_args --read-file $rules
    end

    nono run --profile maki --allow-cwd $nono_args -- maki $argv
end
