#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory.}"
[[ "$CAPTURE_DIR" = /* ]] || { echo 'CAPTURE_DIR must be an absolute path.' >&2; exit 1; }
case "$CAPTURE_DIR/" in "$PROJECT_DIR/"*) echo 'CAPTURE_DIR must be outside the project source.' >&2; exit 1;; esac
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p node --input-type=module <<'NODE'
import { createRequire } from 'node:module'
import { readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'

const url = process.env.CAPTURE_URL
const output = resolve(process.env.CAPTURE_DIR)
let parsed
try { parsed = new URL(url) } catch { console.error('CAPTURE_URL must be an absolute HTTP or HTTPS URL.'); process.exit(1) }
if (!['http:', 'https:'].includes(parsed.protocol)) { console.error('CAPTURE_URL must use HTTP or HTTPS.'); process.exit(1) }
const runtime = join(process.env.HOME, '.local/share/omgithub-playwright')
const require = createRequire(join(runtime, 'package.json'))
let chromium, config
try {
  ;({ chromium } = require('playwright'))
  config = JSON.parse(readFileSync(join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json'), 'utf8'))
  if (process.platform === 'linux') process.env.DISPLAY ||= ':' + readFileSync(join(runtime, 'display'), 'utf8').trim()
} catch (error) {
  console.error(`Browser setup unavailable: ${error.message}`)
  process.exit(75)
}
const transient = error => Object.assign(error instanceof Error ? error : new Error(String(error)), { exitCode: 75 })
let browser
let finalCode = 0
try {
  try { browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 }) }
  catch (error) { throw transient(error) }
  for (const view of [
    { name: 'desktop', width: 1280, height: 800, isMobile: false },
    { name: 'mobile', width: 390, height: 844, isMobile: true }
  ]) {
    let page
    try { page = await browser.newPage({ viewport: { width: view.width, height: view.height }, isMobile: view.isMobile, deviceScaleFactor: 1 }) }
    catch (error) { throw transient(error) }
    const pageErrors = []
    page.on('pageerror', error => pageErrors.push(error.message))
    page.on('response', response => {
      try {
        if (response.status() >= 400 && new URL(response.url()).origin === parsed.origin) {
          pageErrors.push(`HTTP ${response.status()} loading ${response.url()}`)
        }
      } catch {}
    })
    let response
    try { response = await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 45000 }) }
    catch (error) { await page.close().catch(() => {}); throw transient(error) }
    if (!response?.ok()) {
      const status = response?.status()
      await page.close().catch(() => {})
      throw Object.assign(new Error(`Preview returned HTTP ${status ?? 'no response'} for ${url}`), {
        exitCode: !status || [408, 425, 429, 500, 502, 503, 504].includes(status) ? 75 : 1
      })
    }
    try {
      await page.locator(process.env.CAPTURE_READY_SELECTOR || 'body').waitFor({ state: 'visible', timeout: 15000 })
      await page.evaluate(async () => { if (document.fonts?.ready) await document.fonts.ready })
      await page.waitForTimeout(900)
      const rendered = await page.evaluate(() => {
        const body = document.body
        const rect = body?.getBoundingClientRect()
        const visible = [...(body?.querySelectorAll('*') || [])].some(el => {
          const r = el.getBoundingClientRect(), s = getComputedStyle(el)
          return r.width > 2 && r.height > 2 && s.display !== 'none' && s.visibility !== 'hidden' && Number(s.opacity) > 0
        })
        return Boolean(body && rect?.width > 0 && rect?.height > 0 && visible && (body.innerText.trim() || body.querySelector('canvas,svg,img,video')))
      })
      if (!rendered) throw new Error(`No rendered page content found at ${url}`)
      if (pageErrors.length) throw new Error(`Page errors at ${url}: ${pageErrors.join('; ')}`)
      await page.screenshot({ path: join(output, `final-${view.name}.png`), fullPage: false, timeout: 30000 })
      console.log(`Saved ${join(output, `final-${view.name}.png`)} (${view.width}x${view.height})`)
    } catch (error) {
      await page.close().catch(() => {})
      if (error.name === 'TimeoutError' && !browser.isConnected()) throw transient(error)
      throw error
    }
    await page.close()
  }
} catch (error) {
  console.error(error)
  finalCode = error.exitCode || 1
} finally {
  if (browser) {
    try { await browser.close() }
    catch (error) { console.error(`Failed to close capture browser: ${error.message}`); finalCode ||= 75 }
  }
}
process.exitCode = finalCode
NODE
