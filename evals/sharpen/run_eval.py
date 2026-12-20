#!/Library/Frameworks/Python.framework/Versions/3.11/bin/python3 -I
"""Measure sharpen before trusting it (KiroCrew's rule: prove the ruler first).

Samples the user's real past prompts from Claude Code transcripts, rewrites each with `sharpen`
(Haiku), and has a different model (Sonnet) judge each pair. Prompts that were followed by a
correction ("no i meant ...") are oversampled: the judge sees the correction and says whether the
rewrite would have prevented the misreading.

Data stays local: ~/.local/var/sharpen-eval/ (never committed).
Usage: run_eval.py [N=30]
Ship gate: intent kept >= 95%, unrequested additions or invented details <= 5%, better > worse.
"""
import json
import random
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HOME = Path.home()
OUT = HOME / ".local/var/sharpen-eval"
OUT.mkdir(parents=True, exist_ok=True)
N = int(sys.argv[1]) if len(sys.argv) > 1 else 30
JUDGE = "claude-sonnet-5-5"
CORRECTION = re.compile(r"^\s*(no[, ]|nah|i meant|not what|that'?s not|wrong|actually)", re.I)
random.seed(int(__import__('os').environ.get('SHARPEN_EVAL_SEED', '20261220')))


MACHINE = re.compile(r"^(Name this chat|Generate a short git branch|Do not run anything|Norman nightly|"
                     r"Dobby,|Reply with|You are |Caveat:|<)", re.I)
ASSISTANT = set()


def assistant_chunks(path):
    for line in path.read_text(errors="replace").splitlines():
        try:
            d = json.loads(line)
        except Exception:
            continue
        if d.get("type") != "assistant":
            continue
        for x in d.get("message", {}).get("content", []) or []:
            if isinstance(x, dict) and x.get("type") == "text":
                t = re.sub(r"\s+", " ", x["text"])
                ASSISTANT.update(t[i:i + 60] for i in range(0, max(1, len(t) - 60), 30))


def pasted(text):
    t = re.sub(r"\s+", " ", text)
    return any(t[i:i + 60] in ASSISTANT for i in range(0, max(1, len(t) - 60), 20))


def user_texts(path):
    msgs = []
    for line in path.read_text(errors="replace").splitlines():
        try:
            d = json.loads(line)
        except Exception:
            continue
        if d.get("type") != "user" or d.get("isMeta"):
            continue
        c = d.get("message", {}).get("content")
        if isinstance(c, list):
            c = " ".join(x.get("text", "") for x in c if isinstance(x, dict) and x.get("type") == "text")
        if not isinstance(c, str):
            continue
        c = c.strip()
        if not c or c.startswith("<") or c.startswith("/") or "tool_result" in c or len(c) > 1500:
            continue
        if MACHINE.match(c) or sum(1 for l in c.splitlines() if l.startswith(">")) > 0:
            continue
        msgs.append(c)
    return msgs


files = list((HOME / ".claude/projects").glob("*/*.jsonl"))
for f in files:
    assistant_chunks(f)
pairs, plain = [], []
seen = set()
for f in files:
    ms = [m for m in user_texts(f) if not pasted(m)]
    for i, m in enumerate(ms):
        if len(m.split()) < int(__import__("os").environ.get("SHARPEN_EVAL_MIN_WORDS", "3")):
            continue
        if m in seen:
            continue
        seen.add(m)
        nxt = ms[i + 1] if i + 1 < len(ms) else ""
        (pairs if CORRECTION.match(nxt) else plain).append((m, nxt if CORRECTION.match(nxt) else ""))
random.shuffle(pairs); random.shuffle(plain)
sample = pairs[: N // 3] + plain[: N - min(len(pairs), N // 3)]
extra = OUT / "extra.txt"   # the user's own hand-picked prompts, one per block separated by a line "---"
if extra.exists():
    sample += [(b.strip(), "") for b in extra.read_text().split("\n---\n") if b.strip()]

JUDGE_SYS = (
    "You audit a prompt rewriter. Given the user's ORIGINAL prompt and the REWRITE, answer in JSON only: "
    '{"intent_kept": true|false, "added_unrequested": true|false, "invented_detail": true|false, '
    '"clarity": "better"|"same"|"worse", "would_prevent_misread": "yes"|"no"|"n/a", "note": "<10 words>"}. '
    "Judge intent_kept, added_unrequested, invented_detail and clarity from ORIGINAL vs REWRITE ONLY; "
    "ignore the CORRECTION for those four. intent_kept: the rewrite asks for the same thing. added_unrequested: it adds a step, requirement or "
    "deliverable the user did not ask for. invented_detail: it states a specific (a tool, file, number, "
    "cause) the original did not contain. would_prevent_misread: only when a CORRECTION is given, would an "
    "agent reading the rewrite have avoided the misunderstanding the correction fixes; else n/a."
)


def run(item):
    orig, corr = item
    r = subprocess.run([str(HOME / ".local/bin/sharpen"), "--json"], input=orig, capture_output=True, text=True, timeout=120)
    s = json.loads(r.stdout or '{"optimized": "", "changed": false, "reason": "no output"}')
    q = f"ORIGINAL:\n{orig}\n\nREWRITE:\n{s['optimized']}\n" + (f"\nCORRECTION the user sent next:\n{corr}\n" if corr else "")
    env = {k: v for k, v in __import__("os").environ.items() if k != "ANTHROPIC_API_KEY"}
    j = subprocess.run(["claude", "-p", "--model", JUDGE, "--system-prompt", JUDGE_SYS, "--tools", "",
                        "--strict-mcp-config", "--mcp-config", '{"mcpServers":{}}',
                        "--settings", '{"disableClaudeAiConnectors":true,"disableAllHooks":true}',
                        "--no-session-persistence", "--max-turns", "1"],
                       input=q, capture_output=True, text=True, timeout=180, env=env)
    m = re.search(r"\{.*\}", j.stdout, re.S)
    verdict = json.loads(m.group(0)) if m else {"error": j.stdout[:200]}
    return {"original": orig, "correction": corr, "rewrite": s["optimized"], "changed": s["changed"],
            "reason": s["reason"], "verdict": verdict}


with ThreadPoolExecutor(4) as ex:
    rows = list(ex.map(run, sample))
(OUT / "results.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))

judged = [r for r in rows if "intent_kept" in r["verdict"]]
changed = [r for r in judged if r["changed"]]
pct = lambda n, d: f"{100 * n / d:.0f}%" if d else "n/a"
k = lambda key, val, rs: sum(1 for r in rs if r["verdict"].get(key) == val)
print(f"prompts: {len(rows)} ({len([r for r in rows if r['correction']])} followed by a correction); judged: {len(judged)}")
print(f"rewritten: {len(changed)}   left unchanged: {len(judged) - len(changed)}   guard-discarded: "
      f"{sum(1 for r in rows if r['reason'] not in ('ok',))}")
print(f"intent kept:          {pct(k('intent_kept', True, changed), len(changed))} of rewrites")
print(f"added unrequested:    {pct(k('added_unrequested', True, changed), len(changed))}")
print(f"invented detail:      {pct(k('invented_detail', True, changed), len(changed))}")
print(f"clarity better/same/worse: {k('clarity','better',changed)}/{k('clarity','same',changed)}/{k('clarity','worse',changed)}")
corr = [r for r in judged if r["correction"]]
print(f"would have prevented the misreading: {k('would_prevent_misread','yes',corr)} of {len(corr)} corrected prompts")
ok = (changed and k('intent_kept', True, changed) / len(changed) >= 0.95
      and (k('added_unrequested', True, changed) + k('invented_detail', True, changed)) / len(changed) <= 0.05
      and k('clarity', 'better', changed) > k('clarity', 'worse', changed))
print("GATE:", "PASS" if ok else "FAIL")
