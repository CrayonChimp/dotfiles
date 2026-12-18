import { Plugin } from "@opencode/plugin/tui"
import { execFile } from "node:child_process"

const OPENCODE_BIN = `${process.env.HOME}/.opencode/bin/opencode`

function execJSON(args: string[]): Promise<any> {
  return new Promise((resolve, reject) => {
    execFile(OPENCODE_BIN, args, { timeout: 20000 }, (err, stdout) => {
      if (err) return reject(err)
      try {
        resolve(JSON.parse(stdout))
      } catch (e) {
        reject(e)
      }
    })
  })
}

async function fetchLines(): Promise<string[]> {
  const lines = ["— quotas —"]
  try {
    const limits = await execJSON(["api", "get", "/api/experimental/usage/limits"])
    const ws = limits?.data?.workspace
    const budgets = limits?.data?.budgets ?? []
    if (ws?.name) {
      lines.push(`OpenCode: ${ws.name}${budgets.length ? ` (budgets: ${budgets.length})` : " (free, no Go budget)"}`)
    } else {
      lines.push("OpenCode: not signed in")
    }
  } catch {
    lines.push("OpenCode: unavailable")
  }
  try {
    const creds = await execJSON(["auth", "export", "openrouter"])
    const cred = Array.isArray(creds) ? creds.find((c: any) => c.active) ?? creds[0] : undefined
    const key = cred?.value?.key
    if (!key) {
      lines.push("OpenRouter: not connected")
    } else {
      const res = await fetch("https://openrouter.ai/api/v1/auth/key", {
        headers: { Authorization: `Bearer ${key}` },
      })
      const data = await res.json()
      const info = data?.data ?? data
      const daily = info?.free_model_daily_requests
      if (daily) {
        lines.push(`OpenRouter free: ${daily.remaining}/${daily.limit} left (used ${daily.used})`)
      } else if (info?.is_free_tier) {
        lines.push("OpenRouter: free tier")
      } else {
        lines.push("OpenRouter: paid")
      }
    }
  } catch {
    lines.push("OpenRouter: unavailable")
  }
  return lines
}

export default Plugin.define({
  id: "local.quota-sidebar",
  async setup(context) {
    let stopSlot: (() => void) | undefined
    let disposed = false
    const refresh = async () => {
      const lines = await fetchLines().catch(() => ["— quotas —", "quota: unavailable"])
      if (disposed) return
      stopSlot?.()
      stopSlot = context.ui.slot({
        append: "sidebar.content",
        render: () => (
          <box flexDirection="column">
            {lines.map((line, i) => (
              <text fg={i === 0 ? context.theme.text.faint : context.theme.text.muted}>{line}</text>
            ))}
          </box>
        ),
      })
    }
    await refresh()
    const timer = setInterval(() => {
      void refresh()
    }, 60000)
    return () => {
      disposed = true
      clearInterval(timer)
      stopSlot?.()
    }
  },
})
