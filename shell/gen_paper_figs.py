# -*- coding: utf-8 -*-
"""
M5 论文配图生成器：同一套图元数据同时输出矢量 SVG 与高清 PNG。
依赖：Pillow（已装）。字体：Windows CJK（msyh.ttc）。
输出目录：docs/figs/  (fig1..fig5.svg / .png)
"""
import os, math
from PIL import Image, ImageDraw, ImageFont

FONT = "C:/Windows/Fonts/msyh.ttc"
OUTDIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "figs")
os.makedirs(OUTDIR, exist_ok=True)

# ---------- 低层绘制 ----------
def _load_font(size):
    try:
        return ImageFont.truetype(FONT, size)
    except Exception:
        return ImageFont.load_default()

def _dashed_rect(d, box, col, w):
    x0,y0,x1,y1 = box
    dash, gap = 7*w, 5*w
    for (xa,ya,xb,yb) in [(x0,y0,x1,y0),(x1,y0,x1,y1),(x1,y1,x0,y1),(x0,y1,x0,y0)]:
        dist = math.hypot(xb-xa, yb-ya); n=max(1,int(dist//(dash+gap)))
        for i in range(n+1):
            t0=i*(dash+gap)/dist; t1=min(t0+dash/dist,1.0)
            d.line([xa+(xb-xa)*t0, ya+(yb-ya)*t0, xa+(xb-xa)*t1, ya+(yb-ya)*t1], fill=col, width=w)

class Fig:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.items = []   # (kind, params)

    def rect(self, x, y, w, h, fill="#e8f0fb", stroke="#2f5496", txt="", fs=13,
            tcol="#10243e", dashed=False, rx=6, bold=False):
        self.items.append(("rect", dict(x=x,y=y,w=w,h=h,fill=fill,stroke=stroke,
            txt=txt,fs=fs,tcol=tcol,dashed=dashed,rx=rx,bold=bold)))

    def cluster(self, x, y, w, h, title="", fill="#fbfcfe", stroke="#7f7f7f", fs=12):
        self.items.append(("cluster", dict(x=x,y=y,w=w,h=h,title=title,fill=fill,
            stroke=stroke,fs=fs)))

    def arrow(self, x1,y1,x2,y2,label="",col="#444444",fs=11,off=0):
        self.items.append(("arrow", dict(x1=x1,y1=y1,x2=x2,y2=y2,label=label,
            col=col,fs=fs,off=off)))

    def text(self, x, y, txt, fs=12, col="#222222", anchor="center", bold=False):
        self.items.append(("text", dict(x=x,y=y,txt=txt,fs=fs,col=col,
            anchor=anchor,bold=bold)))

    # ---- 渲染 SVG ----
    def _svg_escape(self, s):
        return (s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;"))
    def render_svg(self, path):
        lines = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" '
                 f'viewBox="0 0 {self.w} {self.h}" font-family="Microsoft YaHei, SimSun, sans-serif">']
        for kind, p in self.items:
            if kind == "cluster":
                das = 'stroke-dasharray="7 5"' if True else ""
                lines.append(f'<rect x="{p["x"]}" y="{p["y"]}" width="{p["w"]}" height="{p["h"]}" '
                    f'rx="8" fill="{p["fill"]}" stroke="{p["stroke"]}" stroke-width="1.4" stroke-dasharray="7 5"/>')
                if p["title"]:
                    lines.append(f'<text x="{p["x"]+10}" y="{p["y"]+16}" font-size="{p["fs"]}" '
                        f'fill="{p["stroke"]}" font-weight="bold">{self._svg_escape(p["title"])}</text>')
            elif kind == "rect":
                das = ' stroke-dasharray="6 4"' if p["dashed"] else ""
                lines.append(f'<rect x="{p["x"]}" y="{p["y"]}" width="{p["w"]}" height="{p["h"]}" '
                    f'rx="{p["rx"]}" fill="{p["fill"]}" stroke="{p["stroke"]}" stroke-width="1.6"{das}/>')
                if p["txt"]:
                    fw = "bold" if p["bold"] else "normal"
                    # 多行
                    parts = p["txt"].split("\n")
                    lh = p["fs"]*1.25
                    ty = p["y"] + p["h"]/2 - (len(parts)-1)*lh/2 + p["fs"]*0.35
                    for i,part in enumerate(parts):
                        lines.append(f'<text x="{p["x"]+p["w"]/2}" y="{ty+i*lh:.1f}" font-size="{p["fs"]}" '
                            f'fill="{p["tcol"]}" text-anchor="middle" font-weight="{fw}">{self._svg_escape(part)}</text>')
            elif kind == "arrow":
                col, fs = p["col"], p["fs"]
                # 缩短箭头避免压住目标框
                x1,y1,x2,y2 = p["x1"],p["y1"],p["x2"],p["y2"]
                ang = math.atan2(y2-y1, x2-x1)
                pad = 8
                x2b, y2b = x2 - pad*math.cos(ang), y2 - pad*math.sin(ang)
                x1b, y1b = x1 + pad*math.cos(ang), y1 + pad*math.sin(ang)
                lines.append(f'<line x1="{x1b:.1f}" y1="{y1b:.1f}" x2="{x2b:.1f}" y2="{y2b:.1f}" '
                    f'stroke="{col}" stroke-width="1.6"/>')
                # 箭头
                ah = 8
                a1 = ang + math.radians(150); a2 = ang - math.radians(150)
                lines.append(f'<polygon points="{x2b:.1f},{y2b:.1f} '
                    f'{x2b+ah*math.cos(a1):.1f},{y2b+ah*math.sin(a1):.1f} '
                    f'{x2b+ah*math.cos(a2):.1f},{y2b+ah*math.sin(a2):.1f}" fill="{col}"/>')
                if p["label"]:
                    mx, my = (x1+x2)/2, (y1+y2)/2
                    lines.append(f'<text x="{mx+ (p["off"])}" y="{my-4}" font-size="{fs}" fill="{col}" '
                        f'text-anchor="middle">{self._svg_escape(p["label"])}</text>')
            elif kind == "text":
                fw = "bold" if p["bold"] else "normal"
                anc = "middle" if p["anchor"]=="center" else ("end" if p["anchor"]=="right" else "start")
                lines.append(f'<text x="{p["x"]}" y="{p["y"]}" font-size="{p["fs"]}" fill="{p["col"]}" '
                    f'text-anchor="{anc}" font-weight="{fw}">{self._svg_escape(p["txt"])}</text>')
        lines.append("</svg>")
        with open(path, "w", encoding="utf-8") as f:
            f.write("\n".join(lines))

    # ---- 渲染 PNG ----
    def render_png(self, path, scale=2.6):
        W, H = int(self.w*scale), int(self.h*scale)
        img = Image.new("RGB", (W,H), "white")
        d = ImageDraw.Draw(img)
        S = scale
        def F(sz): return _load_font(int(sz*S))
        for kind, p in self.items:
            if kind == "cluster":
                d.rectangle([p["x"]*S,p["y"]*S,(p["x"]+p["w"])*S,(p["y"]+p["h"])*S],
                    fill=p["fill"], outline=p["stroke"], width=max(1,int(1.4*S)))
                if p["title"]:
                    d.text((p["x"]*S+10*S, p["y"]*S+4*S), p["title"], fill=p["stroke"], font=F(p["fs"]))
            elif kind == "rect":
                box = [p["x"]*S,p["y"]*S,(p["x"]+p["w"])*S,(p["y"]+p["h"])*S]
                if p["dashed"]:
                    _dashed_rect(d, box, p["stroke"], max(1,int(1.6*S)))
                else:
                    d.rectangle(box, fill=p["fill"], outline=p["stroke"], width=max(1,int(1.6*S)))
                if p["txt"]:
                    font = F(p["fs"])
                    parts = p["txt"].split("\n")
                    lh = p["fs"]*1.25*S
                    ty = p["y"]*S + p["h"]*S/2 - (len(parts)-1)*lh/2
                    for i,part in enumerate(parts):
                        bb = d.textbbox((0,0), part, font=font)
                        tw = bb[2]-bb[0]
                        d.text(((p["x"]+p["w"]/2)*S - tw/2, ty+i*lh), part, fill=p["tcol"], font=font)
            elif kind == "arrow":
                x1,y1,x2,y2 = p["x1"]*S,p["y1"]*S,p["x2"]*S,p["y2"]*S
                ang = math.atan2(y2-y1, x2-x1); pad=8*S
                x2b,y2b = x2-pad*math.cos(ang), y2-pad*math.sin(ang)
                x1b,y1b = x1+pad*math.cos(ang), y1+pad*math.sin(ang)
                d.line([x1b,y1b,x2b,y2b], fill=p["col"], width=max(1,int(1.6*S)))
                ah=8*S
                a1=ang+math.radians(150); a2=ang-math.radians(150)
                d.polygon([(x2b,y2b),(x2b+ah*math.cos(a1),y2b+ah*math.sin(a1)),
                    (x2b+ah*math.cos(a2),y2b+ah*math.sin(a2))], fill=p["col"])
                if p["label"]:
                    mx,my=(x1+x2)/2*S,(y1+y2)/2*S
                    font=F(p["fs"]); bb=d.textbbox((0,0),p["label"],font=font); tw=bb[2]-bb[0]
                    d.text((mx+p["off"]*S-tw/2, my-4*S-p["fs"]*S), p["label"], fill=p["col"], font=font)
            elif kind == "text":
                font=F(p["fs"]); bb=d.textbbox((0,0),p["txt"],font=font); tw=bb[2]-bb[0]
                if p["anchor"]=="center": tx=p["x"]*S-tw/2
                elif p["anchor"]=="right": tx=p["x"]*S-tw
                else: tx=p["x"]*S
                d.text((tx, p["y"]*S), p["txt"], fill=p["col"], font=font)
        img.save(path, dpi=(300,300))

# ================= FIG 1：总体架构 =================
def fig1():
    f = Fig(840, 470)
    f.text(420, 18, "图1  护网场景下 C/S 原生架构总体部署", fs=15, bold=True)
    # 公网边界
    f.cluster(20, 50, 800, 150, "公网暴露面（护网重点防护区）")
    # 客户端三端
    f.rect(60, 90, 150, 70, txt="Windows 客户端\n(WinUI 3)", fill="#dbeaff", stroke="#2f5496")
    f.rect(250, 90, 150, 70, txt="Linux 客户端\n(GTK4)", fill="#dbeaff", stroke="#2f5496")
    f.rect(440, 90, 150, 70, txt="macOS 客户端\n(原生)", fill="#dbeaff", stroke="#2f5496")
    f.text(700, 110, "三端共用同一份\nC 通信内核\n(l_4/q_clientcomm)", fs=11, col="#555")
    # SPA 敲门
    f.rect(60, 225, 230, 55, txt="knockd\nSPA 单包授权\n(libnftables)", fill="#fff2cc", stroke="#bf8f00", fs=11)
    # 服务端两栈
    f.cluster(330, 215, 490, 230, "服务端（Linux，三进程最小权限隔离）")
    f.rect(355, 240, 200, 70, txt="netd_A（命令栈）\nSM2 握手 + SM4-GCM\n非 root/chroot/seccomp", fill="#e2efda", stroke="#548235", fs=11)
    f.rect(355, 330, 200, 70, txt="netd_B（推送栈）\n独立长连接\nSM2/SM4-GCM", fill="#e2efda", stroke="#548235", fs=11)
    f.rect(585, 240, 210, 70, txt="bizd\nUnix Socket TLV→JSON\n不持 DB 凭据", fill="#fce4d6", stroke="#c55a11", fs=11)
    f.rect(585, 330, 210, 70, txt="登录/业务/推送微服务\nq_s_vmsv1__*\n(独立后端)", fill="#fce4d6", stroke="#c55a11", fs=11)
    # 箭头
    f.arrow(210, 160, 175, 223, label="TCP 443/自定义", col="#2f5496", off=0)
    f.arrow(325, 160, 455, 238, label="", col="#2f5496")
    f.arrow(590, 160, 690, 238, label="", col="#2f5496")
    f.arrow(175, 258, 355, 275, label="SPA 开门后可达", col="#bf8f00", fs=10)
    f.arrow(555, 275, 585, 275, label="可信 TLV", col="#c55a11", fs=10)
    f.arrow(555, 365, 585, 365, label="JSON over TCP", col="#c55a11", fs=10)
    f.arrow(465, 310, 465, 330, label="复用", col="#548235", fs=10)
    f.render_svg(os.path.join(OUTDIR,"fig1.svg"))
    f.render_png(os.path.join(OUTDIR,"fig1.png"))

# ================= FIG 2：安全通信全链路 =================
def fig2():
    f = Fig(840, 360)
    f.text(420, 18, "图2  安全通信全链路（命令栈 + 推送栈）", fs=15, bold=True)
    # 左：命令栈
    f.cluster(20, 50, 400, 280, "命令长连接（业务请求/响应）")
    f.rect(40, 80, 130, 55, txt="客户端\nC 内核", fill="#dbeaff", stroke="#2f5496", fs=11)
    f.rect(40, 230, 130, 55, txt="登录微服务", fill="#fce4d6", stroke="#c55a11", fs=11)
    f.rect(200, 80, 170, 55, txt="netd_A\nSM2 握手/SM4-GCM\n限流 5/s·IP", fill="#e2efda", stroke="#548235", fs=10)
    f.rect(200, 150, 170, 55, txt="bizd\nUnix Socket\nCHANID 绑定", fill="#fce4d6", stroke="#c55a11", fs=10)
    f.rect(200, 230, 170, 55, txt="业务微服务", fill="#fce4d6", stroke="#c55a11", fs=11)
    f.arrow(170, 107, 200, 107, label="SPA→handshake→LOGIN(取32B Token)", col="#2f5496", fs=9)
    f.arrow(285, 135, 285, 150, label="", col="#548235")
    f.arrow(285, 205, 285, 230, label="AUTHED 请求携 Token", col="#c55a11", fs=9)
    f.arrow(170, 257, 200, 257, label="", col="#c55a11")
    # 右：推送栈
    f.cluster(440, 50, 380, 280, "推送长连接（实时轨迹/报警）")
    f.rect(460, 80, 130, 55, txt="客户端\n推送模块", fill="#dbeaff", stroke="#2f5496", fs=11)
    f.rect(640, 80, 150, 55, txt="netd_B\n独立 chan\n独立 seq", fill="#e2efda", stroke="#548235", fs=10)
    f.rect(640, 180, 150, 55, txt="pushd\n[4B BE len][TLV]", fill="#fce4d6", stroke="#c55a11", fs=10)
    f.rect(460, 270, 330, 45, txt="事件驱动·有数即推（轨迹/报警按组织子树过滤）", fill="#fff2cc", stroke="#bf8f00", fs=10)
    f.arrow(590, 107, 640, 107, label="PUSH_BEGIN→SUB_DELTA", col="#2f5496", fs=9)
    f.arrow(715, 135, 715, 180, label="持久 UDS", col="#548235", fs=9)
    f.arrow(715, 235, 625, 270, label="双回调", col="#c55a11", fs=9)
    f.arrow(625, 270, 590, 135, label="", col="#c55a11")
    f.render_svg(os.path.join(OUTDIR,"fig2.svg"))
    f.render_png(os.path.join(OUTDIR,"fig2.png"))

# ================= FIG 3：SM4-GCM 帧封装 =================
def fig3():
    f = Fig(840, 320)
    f.text(420, 18, "图3  私有二进制帧封装（SM4-GCM，44B 包头作 AAD）", fs=15, bold=True)
    # 包头分段：单元格内只放字节数，下方图例列字段名
    segs = [("magic",4,"#bdd7ee"),("ver",1,"#bdd7ee"),("cmd",2,"#bdd7ee"),
            ("key_id",2,"#bdd7ee"),("flags",1,"#bdd7ee"),("hdr_len",2,"#bdd7ee"),
            ("seq",8,"#ffd966"),("timestamp",8,"#ffd966"),("nonce",12,"#ffd966"),
            ("body_len",4,"#bdd7ee")]
    x = 40; y = 86; h = 50
    total = sum(s[1] for s in segs)
    scale = (840-80)/total
    for name, ln, col in segs:
        w = ln*scale
        # 单元格只画色块（无内文字，避免窄段溢出）
        f.items.append(("rect", dict(x=x,y=y,w=w-1.5,h=h,fill=col,stroke="#2f5496",
            txt="",fs=10,tcol="#10243e",dashed=False,rx=3,bold=False)))
        # 字节数放在单元格中央上方小字
        f.text(x+(w-1.5)/2, y+h/2, f"{ln}B", fs=10, col="#10243e", anchor="middle", bold=True)
        x += w
    f.text(420, y-16, "44B 定长包头（整体作为 GCM 的 AAD 认证）", fs=12, bold=True)
    # 字段名图例（拆两行，避免裁切）
    legend1 = "magic(4)  ver(1)  cmd(2)  key_id(2)  flags(1)  hdr_len(2)"
    legend2 = "seq(8)  timestamp(8)  nonce(12)  body_len(4)   = 44B"
    f.text(420, y+h+24, legend1, fs=10.5, col="#333", anchor="middle")
    f.text(420, y+h+44, legend2, fs=10.5, col="#333", anchor="middle")
    # 密文 + tag
    f.rect(40, 175, 600, 46, txt="SM4-GCM 密文（body_len 字节，业务 TLV 明文经加密）", fill="#e2efda", stroke="#548235", fs=11)
    f.rect(650, 175, 150, 46, txt="16B GCM tag", fill="#f8cbad", stroke="#c55a11", fs=11)
    f.text(40, 244, "IV 派生：IV = nonce_base  XOR  (seq 零扩展至 12B，低 8B 承载 seq 大端)", fs=12, bold=True, anchor="left")
    f.text(40, 270, "禁止随机 IV（GCM nonce 重用属灾难性失效）；seq 单调递增保证 IV 唯一", fs=11, col="#555", anchor="left")
    f.text(40, 296, "防重放：前向滑动窗口 [last+1, last+64] + 时间戳粗筛 ±300s", fs=11, col="#555", anchor="left")
    f.render_svg(os.path.join(OUTDIR,"fig3.svg"))
    f.render_png(os.path.join(OUTDIR,"fig3.png"))

# ================= FIG 4：会话治理状态机 =================
def fig4():
    f = Fig(840, 380)
    f.text(420, 18, "图4  会话治理状态机（qc_keeper，一会话一 gate）", fs=15, bold=True)
    states = [
        ("IDLE", 60, 90, "#dbeaff", "#2f5496"),
        ("ONLINE", 300, 90, "#e2efda", "#548235"),
        ("REAUTHING", 540, 90, "#fff2cc", "#bf8f00"),
        ("RECONNECTING", 300, 240, "#fce4d6", "#c55a11"),
        ("OFFLINE", 540, 240, "#f4b0a0", "#843c0c"),
    ]
    for nm,x,y,fill,st in states:
        f.rect(x, y, 160, 60, txt=nm, fill=fill, stroke=st, fs=13, bold=True)
    f.arrow(220, 120, 300, 120, label="握手/登录成功", col="#333")
    f.arrow(460, 120, 540, 120, label="Token 失效", col="#333", fs=10)
    f.arrow(620, 150, 620, 240, label="重登失败超阈值", col="#843c0c", fs=9)
    f.arrow(540, 210, 460, 210, label="重登成功", col="#333", fs=10)
    f.arrow(460, 270, 380, 270, label="close→敲门→connect→hello→重登", col="#c55a11", fs=9)
    f.arrow(380, 270, 300, 240, label="", col="#c55a11")
    f.arrow(380, 150, 300, 150, label="心跳异常/网络抖动", col="#333", fs=9)
    f.arrow(220, 150, 300, 240, label="主动下线", col="#333", fs=10)
    # 退避说明框
    f.cluster(60, 320, 720, 50, "重连退避")
    f.text(420, 348, "退避 d = min(base·2^(n-1), 30s)，并叠加 ±20% 抖动（防重连风暴）；心跳回 3 不退避", fs=12, col="#333")
    f.render_svg(os.path.join(OUTDIR,"fig4.svg"))
    f.render_png(os.path.join(OUTDIR,"fig4.png"))

# ================= FIG 5：实时推送增量订阅 =================
def fig5():
    f = Fig(840, 360)
    f.text(420, 18, "图5  实时推送增量订阅（M5：第二条独立长连接）", fs=15, bold=True)
    f.rect(60, 70, 180, 60, txt="组织/车辆树\n(UI 勾选)", fill="#dbeaff", stroke="#2f5496", fs=11)
    f.rect(300, 70, 200, 60, txt="qc_push 本地集合\n(唯一真相)", fill="#fff2cc", stroke="#bf8f00", fs=11)
    f.rect(560, 70, 220, 60, txt="netd_B → pushd\nSUB_DELTA ADD/REMOVE", fill="#e2efda", stroke="#548235", fs=11)
    f.arrow(240, 100, 300, 100, label="勾选=ADD", col="#548235", fs=10)
    f.arrow(500, 100, 560, 100, label="变动 delta", col="#548235", fs=10)
    # 分片
    f.rect(300, 170, 200, 50, txt="大集合自动分片\n≤500 ID/帧", fill="#fce4d6", stroke="#c55a11", fs=10)
    f.arrow(400, 130, 400, 170, label="", col="#bf8f00")
    # 重连重放
    f.rect(60, 250, 230, 60, txt="连接恢复\n全量重放(replay_subs)", fill="#dbeaff", stroke="#2f5496", fs=11)
    f.arrow(290, 280, 380, 280, label="UI 无需感知状态", col="#333", fs=9)
    f.arrow(400, 200, 380, 250, label="", col="#c55a11")
    # 回调
    f.rect(560, 240, 220, 35, txt="on_traj 回调（轨迹）", fill="#e2efda", stroke="#548235", fs=11)
    f.rect(560, 285, 220, 35, txt="on_alarm 回调（报警）", fill="#e2efda", stroke="#548235", fs=11)
    f.arrow(560, 100, 600, 240, label="有数即推", col="#548235", fs=10)
    f.text(420, 335, "推送失败自动退化为 mock 本地回放，不阻塞 UI；C# 经 [UnmanagedCallersOnly]+GCHandle 编组回 UI 线程", fs=10, col="#555")
    f.render_svg(os.path.join(OUTDIR,"fig5.svg"))
    f.render_png(os.path.join(OUTDIR,"fig5.png"))

if __name__ == "__main__":
    for fn in (fig1, fig2, fig3, fig4, fig5):
        fn()
    print("figures generated in", os.path.abspath(OUTDIR))
