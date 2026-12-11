#!/bin/zsh
# install.sh - links the scripts into ~/dev/scripts (the path every script and launchd job uses), copies the agent
# definitions and the settings template without overwriting yours, and with -l loads the launchd jobs.
#   ./install.sh       scripts, agents, settings
#   ./install.sh -l    also installs and loads the LaunchAgents in launchd/
set -e
R=${0:A:h}
mkdir -p ~/dev/scripts ~/dev/logs ~/.config/kandev-setup ~/.claude/agents
for f in $R/bin/*; do ln -sf $f ~/dev/scripts/${f:t}; done
for f in $R/agents/*.md; do [[ -e ~/.claude/agents/${f:t} ]] || cp $f ~/.claude/agents/; done
[[ -e ~/.config/kandev-setup/env ]] || cp $R/config/env.example ~/.config/kandev-setup/env
grep -q 'dev/scripts' ~/.zprofile 2>/dev/null || echo 'export PATH="$HOME/dev/scripts:$HOME/.local/bin:$PATH"' >> ~/.zprofile
print "linked $(ls $R/bin | wc -l | tr -d ' ') scripts into ~/dev/scripts. Edit ~/.config/kandev-setup/env next."
if [[ $1 == -l ]]; then
  for p in $R/launchd/*.plist; do
    d=~/Library/LaunchAgents/${p:t}
    sed "s#__HOME__#$HOME#g" $p > $d
    launchctl bootout gui/$UID/${${p:t}%.plist} 2>/dev/null || true
    launchctl bootstrap gui/$UID $d && print "loaded ${p:t}"
  done
fi
