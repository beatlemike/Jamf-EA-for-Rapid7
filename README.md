<img src="Rapid7%20EA%20Icon.png" alt="Rapid7 EA" width="128">

# Rapid7 Insight Agent EAs
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** extension attributes for use in **Jamf** that report the installed Rapid7 Insight Agent version and the last time the agent ran a remote execution collection.

---

## Overview

| Extension Attribute | Checks Agent Installed | Runs Agent Binary | Reads Jobs JSON | Returns Date |
|---------------------|------------------------|-------------------|-----------------|--------------|
| [Rapid7 Version EA](Rapid7%20Version%20EA.zsh) | ✅ | ✅ | ❌ | ❌ |
| [Rapid7 Last Scan EA](Rapid7%20Last%20Scan%20EA.zsh) | ✅ | ❌ | ✅ | ✅ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

**Rapid7 Version EA**
- Checks that the Insight Agent is installed
- Reports the installed agent's Semantic version (e.g., `4.0.x.x`)

**Rapid7 Last Scan EA**
- Checks that the Insight Agent is installed
- Reports the last remote execution collection time, to spot agents that have stopped checking in

---

## Where It Looks

**Agent binary (both EAs):**
```
/opt/rapid7/ir_agent/ir_agent
```

**System-level paths:**
- `/opt/rapid7/ir_agent/components/insight_agent/insight_agent` (Version EA)
- `/opt/rapid7/ir_agent/components/insight_agent/common/config/agent.jobs.tem_realtime.json` (Last Scan EA)

---

## How It Works

### Rapid7 Version EA

1. **Check the agent is installed**
   - Returns `Not Installed` if `ir_agent` is missing or `insight_agent` isn't executable

2. **Pull the version**
   - Runs `insight_agent --version` and grabs the number from the `Semantic` line
   - Returns `Unknown` if no version comes back

| Result | Meaning |
|--------|---------|
| _version number_ | Installed agent version (e.g., `4.0.x.x`) |
| `Unknown` | Agent is installed but didn't return a version |
| `Not Installed` | Agent binary not found |

### Rapid7 Last Scan EA

1. **Check the agent is installed**
   - Returns `Not Installed` if `ir_agent` is missing

2. **Check for the jobs file**
   - Returns `No Scan Found` if `agent.jobs.tem_realtime.json` is missing

3. **Read the timestamp**
   - Pulls the `remote_execution_last_collection_time` epoch value and drops any decimals

4. **Format the date**
   - Converts the epoch to `YYYY-MM-DD hh:mm:ss`
   - Returns `No Scan Found` if the timestamp is empty or can't be converted

| Result | Meaning |
|--------|---------|
| `YYYY-MM-DD hh:mm:ss` | Last collection time, in the Mac computer's local time |
| `No Scan Found` | Jobs JSON missing, timestamp empty, or timestamp couldn't be converted |
| `Not Installed` | Agent binary not found |

---

## Usage

Intended to be deployed as Jamf Extension Attributes:

- Runs as root during inventory update
- Input type **Script** for both EAs
- Set the Data Type to **String** for Rapid7 Version EA
- Set the Data Type to **Date** for Rapid7 Last Scan EA to use "more than x days ago" criteria in Smart Groups

---

## Notes for Developers

- Both EAs set `result` and echo it once at the end, so there are no early exits
- `date -r` can't read decimals, so the Last Scan EA strips them with `${timestamp%%.*}` before converting
- An empty timestamp is checked before calling `date -r`, since macOS `date -r ""` reads it as `0` and returns 1970
- The jobs JSON is read with `awk` and `sed` instead of `jq` to keep it simple

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green
