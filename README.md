# Website Availability Checker

A small Bash script that checks whether one or more websites are reachable and logs the result
with a timestamp and response time. Written for Linux/macOS, and runs under Git Bash on Windows.

## Usage

```bash
chmod +x website_checker.sh
./website_checker.sh https://example.com
./website_checker.sh https://example.com https://github.com https://openai.com
```

Sample output:

```
Mon, 14 Dec 2026 12:44:17: https://example.com is UP. Status: 200. Response time: 0.131848s
Mon, 14 Dec 2026 12:44:19: https://github.com is UP. Status: 200. Response time: 1.382829s
All 2 site(s) are reachable. Log: /path/to/website_status.log
```

## Behaviour

| Case | Result |
| --- | --- |
| 2xx / 3xx response | `UP` with status code and response time |
| 4xx / 5xx response | `DOWN` with the status code |
| DNS failure, timeout, refused connection | `UNREACHABLE` |
| No arguments | prints usage, exit code `2` |

Exit code is `0` when every site is reachable and `1` when any of them is not, so the script can be
dropped into cron, CI or a monitoring job.

Every run appends one line per URL to `website_status.log` in the script's own directory, so it works
no matter which directory you call it from.

## Requirements

- `bash`
- `curl` (ships with Windows 10+, macOS and every mainstream Linux)
- `awk`, `date` (standard)

## Schedule it (optional)

```bash
# every 15 minutes, log to the repo's log file
*/15 * * * * /path/to/website_checker.sh https://example.com >/dev/null 2>&1
```

## Notes

- Redirects are followed (`curl -L`), so `http://` → `https://` and `www` redirects still report `UP`.
- Requests time out after 20 seconds instead of hanging.
- `website_status.log` is git-ignored: it is runtime output, not source.
