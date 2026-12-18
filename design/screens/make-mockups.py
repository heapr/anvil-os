#!/usr/bin/env python3
"""Renders the Anvil OS screen mockups to PNG (needs Playwright + Chromium).
These are design mockups drawn from design/OS_Desktop_Look_Ideas-selection.pdf and
the Stage 1 sway config. They are NOT screenshots of a running system."""
import pathlib, sys
from playwright.sync_api import sync_playwright

OUT = pathlib.Path(__file__).parent

BG = """
<svg class="bg" viewBox="0 0 1456 819" preserveAspectRatio="xMidYMid slice" xmlns="http://www.w3.org/2000/svg">
<rect width="1456" height="819" fill="%(base)s"/>
<rect x="575" y="0" width="1100" height="640" rx="130" fill="%(a)s" transform="rotate(27 1100 320)"/>
<rect x="835" y="100" width="900" height="600" rx="110" fill="%(b)s" transform="rotate(27 1285 400)"/>
<rect x="1070" y="280" width="600" height="500" rx="70" fill="%(c)s" transform="rotate(27 1370 530)"/></svg>"""
BRIGHT = dict(base="#0d2441", a="#143f6a", b="#1b5f86", c="#268896")
DIM = dict(base="#0a1628", a="#0d2c47", b="#10394f", c="#134550")

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:1920px;height:1080px;overflow:hidden;font-family:'Inter','DejaVu Sans',sans-serif;color:#eef2f8;background:#0b1017}
.bg{position:absolute;inset:0;width:100%;height:100%}
.tag{position:absolute;right:18px;bottom:80px;font-size:13px;letter-spacing:.04em;color:#9aa7bd;background:rgba(11,16,23,.72);padding:5px 10px;border-radius:999px;z-index:99}
.abs{position:absolute}
"""

LOGO = """<svg width="%(s)d" height="%(s)d" viewBox="0 0 80 80"><g fill="#5aaeff">
<rect x="0" y="0" width="37" height="37" rx="7"/><rect x="43" y="0" width="37" height="37" rx="7"/>
<rect x="0" y="43" width="37" height="37" rx="7"/><rect x="43" y="43" width="37" height="37" rx="7"/></g></svg>"""

def page(body, label, dim=False, bg=True):
    svg = (BG % (DIM if dim else BRIGHT)) if bg else ""
    return f"<html><head><style>{CSS}</style></head><body>{svg}{body}<div class='tag'>MOCKUP: {label}. Not a screenshot.</div></body></html>"

def boot():
    return page(f"""<div class='abs' style='inset:0;background:#0b1017'></div>
    <div class='abs' style='left:50%;top:330px;transform:translateX(-50%);text-align:center'>
      {LOGO % {'s':110}}
      <div style='margin-top:42px;font-size:40px;font-weight:600;letter-spacing:.38em;padding-left:.38em'>ANVIL</div>
      <svg style='margin-top:36px' width="56" height="56" viewBox="0 0 44 44" fill="none" stroke-width="4"><circle cx="22" cy="22" r="19" stroke="#2a3446"/><path d="M41 22A19 19 0 0 1 22 41" stroke="#5aaeff"/></svg>
    </div>
    <div class='abs' style='bottom:48px;width:100%;text-align:center;font-size:17px;color:#9aa7bd'>Starting up...</div>""", "boot splash", bg=False)

def lock():
    return page("""<div class='abs' style='left:96px;bottom:150px'>
      <div style='font-size:190px;font-weight:200;line-height:1;letter-spacing:-.02em'>11:12<span style='font-size:64px;color:#b8c4d8;letter-spacing:0'>:39 AM</span></div>
      <div style='font-size:36px;margin-top:20px;font-weight:300'>Friday, 18 December</div></div>
    <div class='abs' style='bottom:48px;width:100%;text-align:center;font-size:17px;color:#cfd8e6'>Press any key to sign in</div>
    <div class='abs' style='right:56px;bottom:44px;font-size:22px;color:#cfd8e6'>&#9679;&#9679;</div>""", "lock screen")

def signin():
    return page("""<div class='abs' style='left:50%;top:190px;transform:translateX(-50%);width:450px;text-align:center'>
      <div style='width:190px;height:190px;border-radius:50%;background:#3a4a5f;margin:0 auto;display:flex;align-items:center;justify-content:center'>
        <svg width="90" height="90" viewBox="0 0 24 24" fill="none" stroke="#eef2f8" stroke-width="1.6" stroke-linecap="round"><circle cx="12" cy="8" r="3.6"/><path d="M4.5 20c.6-4 3.8-6 7.5-6s6.9 2 7.500 6"/></svg></div>
      <div style='font-size:34px;margin:26px 0 30px;font-weight:500'>anvil</div>
      <div style='height:62px;border-radius:6px;background:#3a4a5f;border-bottom:3px solid #5aaeff;text-align:left;padding:19px 20px;font-size:19px;color:#cfd8e6'>Password</div>
      <div style='height:62px;border-radius:6px;background:#5aaeff;margin-top:16px;color:#0b1017;font-weight:600;font-size:19px;padding-top:19px'>Sign in</div></div>
    <div class='abs' style='right:56px;bottom:44px;font-size:24px;color:#cfd8e6'>&#x23FB;</div>""", "sign-in screen", dim=True)

TASKBAR = """<div class='abs' style='left:0;right:0;bottom:0;height:64px;background:#0b1017;display:flex;align-items:center;padding:0 22px;border-top:1px solid #1b2330'>
  <div style='display:grid;grid-template-columns:13px 13px;gap:3px'><i style='height:13px;background:#f4c95d;border-radius:2px'></i><i style='height:13px;background:#f4c95d;border-radius:2px'></i><i style='height:13px;background:#f4c95d;border-radius:2px'></i><i style='height:13px;background:#f4c95d;border-radius:2px'></i></div>
  <div style='margin-left:68px;width:390px;height:42px;border-radius:5px;background:#1b2330;font-size:17px;color:#9aa7bd;padding:11px 18px'>Search apps</div>
  <div style='margin-left:42px;display:flex;gap:34px;font-size:22px;color:#cfd8e6'><span>&#128193;</span><span>&#127760;</span><span>&gt;_</span><span>&#127918;</span><span>&#9881;</span></div>
  <div style='margin-left:auto;text-align:right;font-size:15px;line-height:1.25;color:#eef2f8'>11:12 AM<br>18/12/2026</div></div>"""

def desktop_target():
    icons = "".join(f"<div style='width:74px;text-align:center;font-size:15px'><div style='width:64px;height:64px;border-radius:10px;background:#2c4560;margin:0 auto 8px;font-size:30px;line-height:64px'>{g}</div>{n}</div>" for g,n in [("&#128421;","This PC"),("&#127918;","Games"),("&#128465;","Trash")])
    files = "".join(f"<div style='width:130px;text-align:center;font-size:16px'><div style='font-size:50px'>{g}</div>{n}</div>" for g,n in [("&#128193;","School"),("&#128193;","Projects"),("&#128193;","Saves"),("&#128193;","Notes"),("&#128196;","todo.txt"),("&#128196;","readme.md")])
    return page(f"""<div class='abs' style='left:56px;top:40px;display:flex;flex-direction:column;gap:26px'>{icons}</div>
    <div class='abs' style='left:960px;top:60px;width:790px;height:560px;border-radius:12px;background:#1b2028;box-shadow:0 20px 60px rgba(0,0,0,.5);overflow:hidden'>
      <div style='height:48px;background:#242a35;padding:14px 20px;font-size:16px'>Files<span style='float:right;color:#9aa7bd'>&#8212; &nbsp; &#9633; &nbsp; &#10005;</span></div>
      <div style='display:flex;height:512px'>
        <div style='width:190px;padding:14px;border-right:1px solid #2a3446;font-size:16px;line-height:2.1;color:#9aa7bd'><div style='background:#2c4560;color:#eef2f8;border-radius:6px;padding:0 12px'>Documents</div><div style='padding:0 12px'>Downloads</div><div style='padding:0 12px'>Pictures</div><div style='padding:0 12px'>Games</div><div style='padding:0 12px'>Trash</div></div>
        <div style='padding:34px;display:flex;flex-wrap:wrap;gap:26px 34px;align-content:flex-start'>{files}</div></div></div>
    {TASKBAR}""", "design target (from the design PDF)")

def desktop_stage1(launcher=False):
    term = """<div class='abs' style='left:44px;top:44px;width:1020px;height:930px;border-radius:4px;background:#0b1017;border:2px solid #5aaeff;padding:26px 30px;font-family:"DejaVu Sans Mono",monospace;font-size:19px;line-height:1.45;color:#eef2f8;overflow:hidden'>
<div style='color:#5aaeff;font-weight:700;letter-spacing:.2em;margin-bottom:14px'>ANVIL OS</div>
Super+Enter&nbsp;&nbsp;&nbsp;terminal&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Super+D&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;apps / run a command<br>
Super+E&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;files&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Super+Q&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;close window<br>
Super+1..9&nbsp;&nbsp;&nbsp;&nbsp;workspaces&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Super+F&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;fullscreen<br><br>
<span style='color:#5aaeff'>anvil@anvil</span> ~ $ <span style='background:#eef2f8;color:#0b1017'>&nbsp;</span></div>
<div class='abs' style='left:1100px;top:44px;width:760px;height:430px;border-radius:4px;background:#0b1017;border:2px solid #2a3446;padding:22px 28px;font-family:"DejaVu Sans Mono",monospace;font-size:17px;line-height:1.5;color:#cfd8e6'>
<span style='color:#5aaeff'>anvil@anvil</span> ~ $ htop<br>&nbsp;&nbsp;CPU [|||||||&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;27%]<br>&nbsp;&nbsp;Mem [|||||||||||&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;412M/2.0G]<br><br>&nbsp;&nbsp;PID USER&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;CPU% COMMAND<br>&nbsp;&nbsp;&nbsp;212 anvil&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;6.1 sway<br>&nbsp;&nbsp;&nbsp;240 anvil&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;1.3 foot<br>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;1 root&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;0.2 systemd</div>"""
    menu = """<div class='abs' style='left:0;right:0;top:0;height:46px;background:#0b1017;display:flex;align-items:center;padding:0 16px;gap:14px;font-size:18px'><span style='color:#9aa7bd'>Search apps</span><div style='flex:1;height:30px;background:#1b2330;border-radius:3px;padding:3px 12px;color:#eef2f8'>_</div>
    <span style='background:#5aaeff;color:#0b1017;padding:4px 14px'>Terminal</span><span>Files</span><span>Editor</span><span>System monitor</span><span>Network</span><span>Git</span><span>Welcome</span></div>""" if launcher else ""
    bar = """<div class='abs' style='left:0;right:0;bottom:0;height:34px;background:#0b1017;display:flex;align-items:center;font-size:17px;border-top:1px solid #1b2330'>
      <span style='background:#5aaeff;color:#0b1017;padding:5px 16px'>1</span><span style='padding:5px 16px;color:#9aa7bd'>2</span><span style='padding:5px 16px;color:#9aa7bd'>3</span>
      <span style='margin-left:auto;padding-right:18px;color:#eef2f8'>net 10.0.2.15 &nbsp;&nbsp; vol 100% &nbsp;&nbsp; Fri 18 Dec &nbsp;11:12</span></div>"""
    return page(term+menu+bar, "Stage 1 desktop as the config should produce it" + (" with the launcher open (Super+D)" if launcher else ""))

SHOTS = {
  "01-boot-splash": boot, "02-lock-screen": lock, "03-sign-in": signin,
  "04-desktop-design-target": desktop_target,
  "05-desktop-stage1": desktop_stage1,
  "06-launcher-stage1": lambda: desktop_stage1(True),
}

if __name__ == "__main__":
    with sync_playwright() as p:
        b = p.chromium.launch()
        pg = b.new_page(viewport={"width":1920,"height":1080})
        for name, fn in SHOTS.items():
            pg.set_content(fn()); pg.wait_for_timeout(150)
            pg.screenshot(path=str(OUT/f"{name}.png"))
            print("wrote", name)
        b.close()
