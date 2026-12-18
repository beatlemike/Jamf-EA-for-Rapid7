#!/bin/zsh --no-rcs

####################################################################################################
#
# Rapid7 Last Scan EA
#
####################################################################################################
#
# Description
#
#   Script to report the last Rapid7 Insight Agent remote execution collection time.
#   Returns "Not Installed" if the agent isn't present.
#
####################################################################################################
#
# HISTORY
#
#   Version 1.0.0, 12.17.2026, Mike Fredette (@beatlemike)
#
####################################################################################################

####################################################################################################
#
# Do The Thing
#
####################################################################################################

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Rapid7 Paths
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

ir_agent="/opt/rapid7/ir_agent/ir_agent"
jobs_json="/opt/rapid7/ir_agent/components/insight_agent/common/config/agent.jobs.tem_realtime.json"

# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #
# Check if the agent is installed and has a jobs file
# # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # # #

if [[ ! -e "$ir_agent" ]]; then
	result="Not Installed"
elif [[ ! -f "$jobs_json" ]]; then
	result="No Scan Found"
else

	# Extract the last collection timestamp (epoch)
	timestamp=$(/usr/bin/awk '/remote_execution_last_collection_time/ {print $2}' "$jobs_json" | /usr/bin/sed 's/[,"]//g')

	# Drop any decimals so date can read it
	timestamp="${timestamp%%.*}"

	# Format as YYYY-MM-DD hh:mm:ss, empty timestamps skip date so they don't come back as 1970
	[[ -n "$timestamp" ]] && result=$(/bin/date -r "$timestamp" +"%Y-%m-%d %H:%M:%S" 2>/dev/null)
	[[ -z "$result" ]] && result="No Scan Found"

fi

####################################################################################################
#
# Exit
#
####################################################################################################

echo "<result>${result}</result>"
