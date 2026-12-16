# -*- coding: utf-8 -*-
"""
生成《石油科技论坛》投稿 Word 文稿（.docx）。
包含：中英文标题/摘要/关键词、正文（含 5 张图）、GB/T 7714-2015 参考文献（中英文对应）、
基金项目与作者简介占位。
"""
import os
from docx import Document
from docx.shared import Pt, Inches, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, ".."))
FIGDIR = os.path.join(ROOT, "docs", "figs")
OUT = os.path.join(ROOT, "docs", "护网场景下C-S原生架构与国密合规实践_提出问题与解决方案_v2.docx")

doc = Document()

# ---- 基础样式（仿期刊：宋体正文，黑体标题） ----
def set_cjk(style_name, font="宋体", size=None):
    st = doc.styles[style_name]
    st.font.name = font
    st._element.rPr.rFonts.set(qn('w:eastAsia'), font)
    if size: st.font.size = Pt(size)

set_cjk("Normal", "宋体", 10.5)
# 标题字体
for h, sz in (("Heading 1", 13), ("Heading 2", 12), ("Heading 3", 11)):
    set_cjk(h, "黑体", sz)

def add_para(text, size=10.5, bold=False, align=None, font="宋体", space_after=6, first_indent=None, italic=False):
    p = doc.add_paragraph()
    if align is not None: p.alignment = align
    if first_indent: p.paragraph_format.first_line_indent = Pt(first_indent)
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing = 1.5
    r = p.add_run(text)
    r.font.name = font; r.font.size = Pt(size); r.bold = bold; r.italic = italic
    r._element.rPr.rFonts.set(qn('w:eastAsia'), font)
    return p

def add_title(text, size=16, bold=True):
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(10); p.paragraph_format.line_spacing = 1.4
    r = p.add_run(text); r.font.name="黑体"; r.bold=bold; r.font.size=Pt(size)
    r._element.rPr.rFonts.set(qn('w:eastAsia'), "黑体")
    return p

def add_fig(path, caption):
    # 图片居中，宽度 15cm
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(4); p.paragraph_format.space_after = Pt(2)
    if os.path.exists(path):
        p.add_run().add_picture(path, width=Cm(15))
    else:
        p.add_run("[图缺失: %s]" % path)
    cap = doc.add_paragraph(); cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cap.paragraph_format.space_after = Pt(10)
    r = cap.add_run(caption); r.font.name="宋体"; r.font.size=Pt(9); r.italic=True
    r._element.rPr.rFonts.set(qn('w:eastAsia'), "宋体")

def add_table(headers, rows):
    t = doc.add_table(rows=1, cols=len(headers))
    try:
        t.style = "Table Grid"
    except Exception:
        pass
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = t.rows[0].cells
    for i, h in enumerate(headers):
        hdr[i].text = ""
        run = hdr[i].paragraphs[0].add_run(h)
        run.bold = True; run.font.size = Pt(9); run.font.name = "黑体"
        run._element.rPr.rFonts.set(qn('w:eastAsia'), "黑体")
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            cells[i].text = ""
            run = cells[i].paragraphs[0].add_run(val)
            run.font.size = Pt(8.5); run.font.name = "宋体"
            run._element.rPr.rFonts.set(qn('w:eastAsia'), "宋体")
    for r in t.rows:
        r.cells[0].width = Cm(2.6)
        if len(r.cells) > 1:
            r.cells[1].width = Cm(6.2)
        if len(r.cells) > 2:
            r.cells[2].width = Cm(6.2)
    return t

# ===================== 题名与作者 =====================
add_title("护网常态化下油气运维系统公网暴露面治理", 16)
add_title("——基于 C/S 原生架构重构与国密合规实践", 14)
# 作者（占位）
p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_after = Pt(2)
r = p.add_run("作者一，作者二，作者三"); r.font.size=Pt(11); r.font.name="宋体"
r._element.rPr.rFonts.set(qn('w:eastAsia'),"宋体")
p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("（作者单位全称，省市 邮编）"); r.font.size=Pt(9.5); r.font.name="宋体"; r.italic=True
r._element.rPr.rFonts.set(qn('w:eastAsia'),"宋体")

# ===================== 摘要（中文） =====================
add_para("摘  要：", size=10.5, bold=True, space_after=2)
CN_ABSTRACT = (
"针对护网常态化下油气运维管理系统公网暴露面过大、Web 管理端易被扫描入侵的问题，本文提出以 C/S "
"原生架构替代 B/S Web 管理端的重构方案，并实现通信全链路国密合规。服务端采用 knockd、netd、"
"bizd 三进程最小权限隔离：knockd 基于单包授权（SPA）实现端口隐身与动态放行；netd 完成 SM2 握手与 "
"SM4-GCM 加密通道构建，以 44 字节定长包头整体作为 GCM 附加认证数据（AAD），由 nonce 基与序列号异或"
"派生 IV 并禁止随机 IV，配合前向滑动窗口与时间戳粗筛抵御重放；bizd 经 Unix 域套接字 TLV 转发且"
"不持有数据库凭据。客户端以纯 C 通信内核实现 Windows、Linux、macOS 三端复用，并引入会话治理状态机"
"与第二条独立长连接的实时推送栈。试点表明，该架构在公网暴露下具备抗扫描、抗重放与国密合规能力，"
"端到端联调全部通过，可为油气行业暴露面治理与密评改造提供参考。"
)
add_para(CN_ABSTRACT, size=10.5, first_indent=21, space_after=6)
add_para("关键词：护网；公网暴露面；C/S 原生架构；国密算法；SM2；SM4-GCM；单包授权；等保三级",
         size=10, bold=False, space_after=10)

# ===================== Abstract（英文） =====================
add_para("Abstract: ", size=10.5, bold=True, space_after=2)
EN_ABSTRACT = (
"Under the normalized \"HuWang\" (cyber defense drill) campaign, oil & gas operation-and-maintenance "
"management systems face an oversized public-network exposure surface and Web-based management portals "
"that are prone to scanning and intrusion. This paper proposes refactoring such systems from the "
"traditional B/S Web architecture to a C/S native architecture, with full-link compliance under the "
"Chinese national cryptography (SM) algorithm system. The server adopts a three-process least-privilege "
"isolation model—knockd, netd and bizd: knockd implements port stealth and dynamic allow-listing via "
"Single Packet Authorization (SPA); netd performs SM2 handshake and builds an SM4-GCM secure channel, "
"using a 44-byte fixed header as the GCM Additional Authenticated Data (AAD) and deriving the IV by "
"XOR-ing a nonce base with the sequence number (random IV strictly forbidden), combined with a forward "
"sliding window and a timestamp coarse filter against replay; bizd forwards via Unix-domain-socket TLV "
"without holding database credentials. The client shares a pure-C communication core across Windows, "
"Linux and macOS, and introduces a session-governance state machine plus a second independent TCP "
"connection for real-time push. The pilot shows the architecture provides anti-scanning, anti-replay "
"and SM-compliant capabilities under public exposure, with all end-to-end tests passing, offering a "
"reference path for exposure-surface governance and cryptographic-evaluation retrofit in the oil & gas sector."
)
add_para(EN_ABSTRACT, size=9.5, first_indent=0, space_after=6)
add_para("Keywords: HuWang; public-network exposure surface; C/S native architecture; national cryptography; "
         "SM2; SM4-GCM; Single Packet Authorization; classified protection Level 3", size=9, space_after=10)

# ===================== 正文 =====================
# 标题辅助函数
def H1(t): add_para(t, size=13, bold=True, space_after=4, font="黑体")
def H2(t): add_para(t, size=12, bold=True, space_after=3, font="黑体")
def H3(t): add_para(t, size=11, bold=True, space_after=2, font="黑体")

H1("0  引言")
add_para(
"护网行动已成为国家关键信息基础设施安全防护的常态化机制，攻击方在实战化演练中对暴露在公网上的"
"管理类系统实施高强度探测、漏洞利用与横向移动。油气行业作为重点防护领域，其车辆管理、运维监控等"
"业务系统长期以 B/S（浏览器/服务器）Web 管理端对外提供服务：服务器端需长期开放 HTTP/HTTPS 端口，"
"并承载会话管理、鉴权与大量业务逻辑，一旦 Web 框架或中间件出现漏洞，攻击者可借此直接触达后台与"
"数据库，暴露面与攻击收益均居高不下。", first_indent=21)
add_para(
"在等保三级与商用密码应用安全性评估（密评）双重要求下，仅依靠网络边界防护已难以满足“实战化、体系化、"
"常态化”的防护目标。本文结合某油气企业车辆管理系统的试点改造，提出以 C/S（客户端/服务器）原生架构"
"替代 Web 管理端的技术路线：以纯 C 语言实现跨平台通信内核，配合服务端三进程最小权限隔离与国密"
"SM2/SM3/SM4 算法体系，从协议层与架构层同时收敛暴露面、提升抗扫描与抗重放能力，并为密评提供可审计的"
"技术实现。文中所述为实验室试点环境下的工程实践，相关设计目标对标等保三级与 GB/T 39786 要求，"
"正式测评工作尚在推进中。全文结构安排如下：第 1 章剖析网络安全威胁与 Web 端易受攻击性（提出问题），"
"第 2 章提出并论证 C/S 原生架构的系统性解决方案，第 3—8 章依次展开国密合规、工程化治理、实时推送、"
"试点验证、局限与展望及结论。", first_indent=21, space_after=10)

H1("1  网络安全威胁与 Web 端易受攻击性分析（提出问题）")
add_para(
"护网实战化攻防表明，攻击方普遍遵循“侦察→武器化→投递→利用→安装→指挥控制→行动”的杀伤链（Kill Chain）"
"展开作业，且高度依赖公网暴露的 Web 服务作为首要入口。本章从攻击方法入手，剖析当前主流攻击的原理、工具、"
"攻击路径与常见漏洞，进而揭示 B/S（浏览器/服务器）架构在公网暴露下的固有脆弱性，凝练出后续章节必须解决的"
"核心安全问题。", first_indent=21)

H2("1.1  当前主流网络攻击方法")
add_para(
"（1）资产测绘与全网扫描。攻击者在未触达目标前即可通过测绘平台与扫描器批量发现暴露的 HTTP/HTTPS 服务，"
"结合响应头、证书、页面特征形成资产指纹库，为后续漏洞匹配提供目标清单。", first_indent=21)
add_para(
"（2）Web 应用攻击。以 SQL 注入、XSS、SSRF、XML 外部实体（XXE）、不安全反序列化导致的远程代码执行（RCE）、"
"文件上传与路径遍历为主；框架与中间件历史漏洞（如 Spring、Struts、Shiro、ThinkPHP、Log4j JNDI 注入、"
"Tomcat/WebLogic 未授权访问）是高频入口；此类攻击无需物理接触，纯粹通过互联网即可发起。", first_indent=21)
add_para(
"（3）身份与凭证攻击。弱口令爆破、口令复用、JWT/Session 伪造、水平/垂直越权与 Cookie 劫持等，目标直指系统的"
"认证与授权边界，一旦突破即可冒用合法身份访问后台数据。", first_indent=21)
add_para(
"（4）武器化利用与 C2。获得入口后植入 webshell、内存马，借助 C2 框架建立持久控制通道，规避日志与防御。", first_indent=21)
add_para(
"（5）横向移动与提权。以内网信任关系、域控弱点与凭据窃取为基础，从单点失陷扩展至整网，是“打点—控权—窃密”"
"链条的关键环节。", first_indent=21, space_after=6)

H2("1.2  B/S 架构成为主要攻击入口的原理分析")
add_para(
"B/S（浏览器/服务器）架构将业务逻辑、会话管理、身份鉴权与数据访问高度收敛于“Web 容器 + 应用服务器”这一"
"标准化入口，导致暴露面与攻击收益同时居高不下，具体体现在六个方面。", first_indent=21)
add_para(
"（1）端口长期可达且难以隐身。HTTP/HTTPS 端口须 7×24 持续开放供浏览器访问，天然成为全网自动化扫描的目标，"
"无法像私有协议那样做到“无敲门不可达”。", first_indent=21)
add_para(
"（2）攻击面标准化、指纹可识别。URL 路径、响应头、Cookie 与框架特有页面（如特定 404、X-Powered-By）使资产"
"测绘与漏洞—指纹匹配极其高效，攻击者可批量筛选同构目标并实施规模化利用。", first_indent=21)
add_para(
"（3）信任边界与业务边界重合。Web 容器同时承载鉴权与业务，任一组件（框架/中间件/依赖库）出现漏洞即可直达"
"后台与数据库；且依赖链冗长（npm、Maven 等第三方组件）持续引入未知 CVE，补丁滞后即形成可利用窗口。", first_indent=21)
add_para(
"（4）会话与状态集中。Session、Cookie、JWT 等凭证集中于服务端，一旦认证或令牌实现存在缺陷，攻击可伪造身份、"
"越权访问乃至横向移动。", first_indent=21)
add_para(
"（5）浏览器侧风险被天然放大。XSS、CSRF 等利用浏览器对页面的信任，前端代码与 API 接口对访问者完全暴露，"
"接口枚举与越权探测成本极低。", first_indent=21)
add_para(
"（6）隔离粒度粗、难落最小权限。Web 应用常共享一个重量级运行时（JVM/.NET/Node），一旦失陷往往整站沦陷；若"
"进一步采用浏览器内核方案（Electron、WebView2、CEF），还将引入 Chromium 庞大的攻击面与沙箱逃逸风险。", first_indent=21, space_after=6)

H2("1.3  本章小结：Web 端暴露的核心安全问题")
add_para(
"综上，B/S Web 管理端在公网暴露下的安全风险可凝练为六类相互关联的问题：①公网端口长期可达、无法隐身，"
"面临全网自动化扫描；②协议与实现高度标准化，攻击者可低成本完成指纹识别与规模化利用；③信任边界与业务"
"边界重合，单点漏洞即可直达数据通路；④会话与凭证集中，认证缺陷易被放大为横向移动；⑤浏览器侧攻击面"
"（XSS/CSRF）天然存在；⑥隔离粒度粗，失陷影响面广且难落最小权限。这六类问题构成了本文要解决的“暴露面"
"过大、攻击门槛过低”的核心矛盾，第 2 章将据此提出 C/S 原生架构的系统性解决方案。", first_indent=21, space_after=10)

H1("2  C/S 原生架构防护原理与总体解决方案（解决问题）")
add_para(
"针对第 1 章提出的六类安全问题，本章首先阐明 C/S 原生架构从原理上规避上述攻击手段的机理，进而给出系统的"
"总体架构设计与核心安全机制——后者是前者的工程化实现，二者共同构成“收敛暴露面、抬高攻击门槛、落实最小"
"权限”的系统性解决方案。", first_indent=21)

H2("2.1  防护原理：C/S 原生架构对 Web 端攻击手段的规避")
add_para(
"相较 B/S 架构，C/S 原生架构从协议层与架构层同时抬高攻击门槛，可在原理上规避第 1 章所述大部分攻击路径，"
"其机理与第 1 章问题逐一对应（对比见表1）。", first_indent=21)
add_para(
"（1）暴露面收敛与端口隐身。公网端口在 SPA 单包授权通过前处于防火墙“隐身”状态，非标准私有协议无浏览器、"
"无 Web 容器、无 URL/指纹，直接消解第 1 章问题①——资产测绘与自动化武器化基本失效（SPA 的单包语义与 UDP 选型详见 2.1.1 节）。", first_indent=21)
H3("2.1.1  单包授权（SPA）与敲门服务为何选用 UDP")
add_para(
"单包授权（Single Packet Authorization，SPA）是一种端口/服务隐身技术：客户端在连接受保护服务之前，先发送一个"
"经过加密或带消息认证码（如 HMAC-SM3）签名的单播数据包（即“敲门包”）；服务端敲门守护进程（knockd）收到后"
"校验其签名与时效性，校验通过才经由防火墙（nftables）动态放行该源 IP 对真实服务端口的访问（写入带 TTL 的临时"
"放行规则），校验失败的数据包则被静默丢弃——不建立连接、不回任何应答。本系统 knockd 仅持有 CAP_NET_ADMIN，"
"通过 libnftables 直连内核在验签通过后下发带 TTL 的临时规则，核心逻辑控制在约 600 行，其 SPA 包经 HMAC-SM3 "
"签名并附带序列号以抗重放。", first_indent=21)
add_para(
"敲门服务选用 UDP 而非 TCP，可从 SPA 的“单包”语义与“隐身”目标两方面说明。", first_indent=21, space_after=4)
add_para(
"（a）SPA 要求以“单个数据包”承载全部授权信息，并在“端口完全隐身（防火墙 DROP 策略）”状态下被服务端处理。"
"UDP 是无连接、无三次握手的数据报协议，一个 UDP 数据报即可将签名后的敲门载荷送达 knockd 监听的 UDP 端口并由"
"应用层直接核验；而 TCP 必须先完成三次握手（SYN→SYN-ACK→ACK）才能传送任何应用数据，若受保护端口处于 DROP "
"隐身，TCP SYN 会被防火墙静默丢弃、服务器 TCP 协议栈不会将数据交付应用进程，knockd 便收不到敲门包。若另开一个"
"独立 TCP 端口专供敲门，该端口本身又会成为可被全网扫描与探测的暴露面（SYN 探测会得到 SYN-ACK 应答，反而暴露"
"“此处有服务”），与隐身目标相悖。", first_indent=21)
add_para(
"（b）UDP 在收到非法探测时“收到即验、验不过即丢、不回包”，攻击者单次探测无法确认 knock 服务是否存在（不存在 "
"SYN-ACK 这类可确认信号）；且 UDP 无连接状态、无握手、无会话表，敲门通道攻击面极小——它只做签名校验、不做会话"
"管理，天然抗 SYN flood 之类的资源耗尽攻击。反观 TCP，其序列号、状态机与连接表本身又会引入可被指纹识别与利用的"
"额外攻击面。", first_indent=21)
add_para(
"（c）从工程实现看，选用 UDP 使 knockd 得以在“零前置连接状态”下完成验签与放行，完美契合“默认不信任、先认证后"
"暴露”的零信任原则，也避免了为敲门通道单独维护 TCP 监听与并发连接所带来的复杂度与风险。", first_indent=21, space_after=6)
add_para(
"（2）协议不透明与强制认证。业务采用私有二进制协议（非 HTTP），连接前必须完成 SM2 握手；未授权者既连不上、"
"也解不开、更改不动——44 字节包头整体作为 GCM 附加认证数据，任何篡改均被标签校验拒绝（工程实现见 2.3.2 节），"
"对应消解问题②的“指纹可识别”与“未授权可达”。", first_indent=21)
add_para(
"（3）信任边界与业务分离、最小权限。服务端以多进程隔离（knockd、netd、bizd），netd 不持有数据库凭据，即便"
"单点失陷也难以直达数据通路，针对性消解问题③与问题⑥（总体设计见 2.2 节）。", first_indent=21)
add_para(
"（4）无浏览器侧攻击面。原生客户端不含 JavaScript 执行环境，XSS、CSRF 等基于浏览器的攻击路径从源头消失，"
"直接消解问题⑤。", first_indent=21)
add_para(
"（5）契合零信任思想。每条连接独立 worker、独立会话治理与递归锁，天然贯彻“默认不信任、持续验证”的零信任"
"原则[7]，避免 Web 架构中“内网即可信”的隐含假设，缓解问题④中的凭证集中风险。", first_indent=21)
add_para(
"（6）依赖精简、运行时可审计。纯 C 通信内核体积可控，密码能力仅在最终链接期引入（如铜锁 Tongsuo），其已知"
"漏洞面远小于 Web 技术栈，便于等保/密评环境下的独立裁剪与审计，从根本上压缩问题②与问题⑥的依赖面。", first_indent=21, space_after=6)
add_table(
    ["对比维度", "B/S（Web）架构", "C/S 原生架构"],
    [
        ["公网端口", "HTTP/HTTPS 长期开放，全网可扫", "SPA 敲门前不可达，端口隐身"],
        ["协议与指纹", "标准化 HTTP，指纹可识别、易批量匹配", "私有二进制协议，无指纹、无 URL"],
        ["未授权连接", "可直接触达 Web 容器与登录入口", "须先 SM2 握手，连不上即无解"],
        ["篡改/重放", "依赖应用层校验，易被绕过", "包头即 AAD + 16B GCM 标签，强制验真"],
        ["浏览器攻击面", "存在 XSS/CSRF/同源策略滥用", "无浏览器、无 JS，此类路径消失"],
        ["失陷影响范围", "Web 运行时共享，常整站沦陷", "多进程最小权限隔离，单点难扩"],
        ["依赖与 CVE 面", "框架/中间件/组件庞大且持续", "纯 C 内核+链接期密码库，可控"],
    ],
)
add_para("表1  B/S 与 C/S 原生架构的攻击面与防护能力对比", size=9, italic=True,
         align=WD_ALIGN_PARAGRAPH.CENTER, space_after=10)

H2("2.2  总体架构设计")
add_para(
"系统采用“客户端三端复用 + 服务端三进程隔离”的总体结构（图1）。服务端仅暴露经 SPA 敲门后才动态放行的"
"网络端口，对外不以任何形式开放 Web 服务；客户端与服务器之间所有业务往来均经由加密通道，后台微服务"
"不直接暴露于公网。", first_indent=21)
add_fig(os.path.join(FIGDIR,"fig1.png"), "图1  护网场景下 C/S 原生架构总体部署")
H3("2.2.1  客户端三端复用")
add_para(
"客户端通信内核以纯 C 语言实现（l_4/q_clientcomm 等分层库），向上提供 C ABI 门面，向下屏蔽平台差异；"
"Windows（WinUI 3）、Linux（GTK4）、macOS（原生 AppKit）三端 UI 外壳共享同一份通信内核。该设计避免了"
"浏览器内核方案（Electron、WebView2 等）引入的庞大运行时与额外暴露面，也便于在等保环境下对通信模块"
"进行独立审计与裁剪。", first_indent=21)
H3("2.2.2  服务端三进程隔离")
add_para(
"服务端由 knockd、netd、bizd 三个独立进程组成，遵循最小权限原则：（1）knockd 仅持有 CAP_NET_ADMIN，"
"负责 SPA 验签与 nftables 动态放行，核心逻辑控制在约 600 行；（2）netd 处理公网 TCP 接入，完成 SM2 握手"
"与 SM4-GCM 解密、字段校验与限流，以非 root 身份运行并支持 chroot 与 seccomp 沙箱，不持有任何数据库"
"凭据；（3）bizd 通过 Unix 域套接字接收 netd 发来的可信 TLV，转换为 JSON over TCP 转发至下游微服务，"
"自身亦不持有数据库凭据。三层职责分离使“被攻破面”被严格限制：即便 netd 失陷，攻击者也难以直接获取"
"后台数据通路与凭据。", first_indent=21, space_after=10)

H2("2.3  核心安全防护机制")
add_para(
"上述防护原理在工程上由以下核心安全机制落地实现。", first_indent=21)
H3("2.3.1  SPA 单包授权与端口隐身")
add_para(
"系统公网端口默认处于防火墙“隐身”状态，knockd 监听 UDP 敲门端口，仅当客户端发来经预共享密钥认证的单包"
"（SPA）且验签通过后，才通过 libnftables 在 netfilter 集合中写入带 TTL（默认 300 s）的放行元素，使目标"
"端口在有限时间内可达。敲门端口与业务端口分离，且放行条目具备时效，有效抑制全网扫描与 0day 暴露窗口。"
"长连接重建时必须重新敲门，避免放行过期后出现“连接失败且原因不明”的运维盲区。", first_indent=21)
H3("2.3.2  SM2 握手与 SM4-GCM 安全通道")
add_para(
"客户端与 netd 经 SPA 开门后建立 TCP 连接，首先完成 SM2 椭圆曲线密钥协商，派生会话密钥（SM4-128）。"
"此后所有业务报文采用 SM4-GCM 认证加密，帧格式如图2、图3 所示：每个报文由 44 字节定长包头、SM4-GCM "
"密文与 16 字节 GCM 标签组成。关键设计如下。", first_indent=21)
add_para(
"（1）包头即 AAD。44 字节包头（magic 4B、版本 1B、命令字 2B、密钥标识 2B、标志位 1B、包头长度 2B、"
"序列号 8B、时间戳 8B、nonce 12B、包体长度 4B）整体作为 GCM 的附加认证数据，任何对包头（含命令字、"
"序列号、长度）的篡改都会在解密阶段被 GCM 标签校验拒绝。", first_indent=21)
add_para(
"（2）IV 由 nonce 基与序列号异或派生（IV = nonce_base XOR seq，seq 零扩展至 12 字节、低 8 字节承载 "
"seq 大端），严格禁止随机生成 IV——GCM 的 nonce 重用属灾难性失效；序列号单调递增保证每次通信 IV 唯一。"
"（3）16 字节 GCM 标签提供密文完整性与来源认证。", first_indent=21)
add_fig(os.path.join(FIGDIR,"fig2.png"), "图2  安全通信全链路（命令栈与推送栈）")
add_fig(os.path.join(FIGDIR,"fig3.png"), "图3  私有二进制帧封装（SM4-GCM，44B 包头作 AAD）")
H3("2.3.3  防重放与时间窗")
add_para(
"接收端维护前向滑动窗口，仅接受序列号落在 (last, last+64] 区间内的报文，超出窗口（重放或超前跳号）一律"
"拒绝，窗口跨度上限钳制为 64；同时以时间戳作 ±300 s 粗筛，作为不依赖严格时钟同步的辅助判据。该模型"
"无需缓存历史 nonce，避免为防重放而引入的内存膨胀与拒绝服务风险。", first_indent=21)
H3("2.3.4  身份认证与口令派生")
add_para(
"登录采用“服务端下发 salt + 客户端本地派生 + 动态口令”的复合机制：客户端先以 SALT_QUERY 命令向服务端"
"获取按账号下发的 salt（16 字节），再本地执行 PBKDF2-HMAC-SM3（迭代次数默认 100 000、输出 32 字节）"
"派生口令哈希，避免明文口令落地或传输；登录同时携带基于 HMAC-SM3 的一次性动态口令（TOTP）。认证成功后"
"服务端下发 32 字节会话 Token，Token 绑定通道标识、用户标识、设备标识与源 IP，后续业务请求须携此 Token "
"方可在已认证（AUTHED）状态通行。内核遵循“不存储口令、不存储口令哈希”的红线，重登时经回调向 UI 现取"
"凭据并即用即清。", first_indent=21)
H3("2.3.5  最小权限与服务隔离")
add_para(
"netd 对每个源 IP 实施多维限流：新建连接速率 5 次/秒、并发连接上限 8、登录失败 20 次/300 s 即拉黑 1 800 s，"
"显著抬高在线暴力破解成本；bizd 与下游微服务之间采用 Unix 域套接字可信内通，并以通道标识（CHANID）绑定"
"会话上下文。netd、bizd 均不持有数据库凭据，数据库访问收敛于下游微服务侧，进一步收敛凭据暴露面。",
first_indent=21, space_after=10)

H1("3  国密算法合规设计")
add_para(
"系统密码应用全面采用国家密码管理局发布的 SM 系列算法：非对称密钥协商使用 SM2（GM/T 0003），对称加密"
"与认证使用 SM4-GCM（GM/T 0002 工作模式扩展），杂凑与消息认证使用 SM3（GM/T 0004），动态口令与 salt "
"派生基于 HMAC-SM3。算法实现依托铜锁（Tongsuo）密码库，且仅在最终可执行文件链接期引入，中间静态库不"
"直接依赖密码学实现，利于依赖审计与替换升级。以上设计对标《信息安全技术 信息系统密码应用基本要求》"
"（GB/T 39786—2021）中关于物理和环境安全、网络和通信安全、设备和计算安全、应用和数据安全四个层面的"
"密码应用要求，以及《信息安全技术 网络安全等级保护基本要求》（GB/T 22239—2019）第三级关于通信传输"
"完整性、保密性的条款。需注意，本文所述为工程实现层面对上述标准的符合性设计，正式密评与等保测评"
"尚未完成。", first_indent=21, space_after=10)

H1("4  工程化治理与接口稳定性")
add_para(
"为满足护网场景下快速迭代与跨端一致性的要求，项目建立了一套工程铁律：代码按 l_1~l_4 四层组织，分层"
"单向依赖（上层依赖下层、同层禁止互调），库命名遵循 q_xxx→libqxxx.a 的规范，每个函数独立成一个 .c 源文件，"
"并配套 api/、ut/ 与模块 Makefile。整套客户端通信内核由 236 个 C 源文件、16 个 q_ 模块构成，服务端含 "
"6 个常驻进程/微服务，累计 70 个提交，全部端到端联调脚本（e2e）可重复执行。", first_indent=21)
add_para(
"跨端接口稳定性通过“ABI 版本门面”治理：C 内核以 C ABI 向三端暴露统一门面，ABI 版本从 v1 演进至 v8，"
"结构体尺寸（如 company 128 B、vehicle 312 B、query 5 256 B、alarm 272 B）由 vms_struct_size 自检"
"机制在加载期校验，C# 侧以 ExpectedAbiVersion 强制对齐，从机制上杜绝“Mock 能过、真库全废”或结构体"
"错位导致的静默故障。这种“协议常量集中定义、客户端与微服务共用、禁止各自硬编码”的约定，是大规模"
"C/S 系统在长期运维中保持接口一致性的关键。", first_indent=21, space_after=10)

H1("5  实时推送设计")
add_para(
"油气运维场景要求车辆轨迹、报警等数据“有数即推”。传统轮询在护网高安全通道下既增加握手开销，又难以"
"保证实时性。本文在 M5 阶段引入独立的实时推送栈（图2 右、图5）：在命令长连接之外，建立第二条独立的"
"TCP 长连接，专用于推送，由 netd_B 与 pushd 微服务承载，复用同一套 SM2/SM4-GCM 安全通道。", first_indent=21)
add_fig(os.path.join(FIGDIR,"fig5.png"), "图5  实时推送增量订阅（M5：第二条独立长连接）")
H2("5.1  增量 delta 订阅与分片")
add_para(
"客户端以“本地订阅集合为唯一真相”：UI 每次勾选/取消只发送变动 delta（ADD/REMOVE），未连接时仅改集合、"
"连接恢复后由推送模块全量重放（replay_subs），调用方因此完全无需感知连接状态。大订阅集合自动按约 500 个"
"车辆 ID/帧分片（5 000 辆车的单位全量订阅约 10 帧），服务端逐帧合并，避免单帧超过 TLV 长度上限。", first_indent=21)
H2("5.2  会话治理与重连")
add_para(
"长连接的会话治理由 qc_keeper 模块（13 个 .c）负责，状态机涵盖 ONLINE、REAUTHING、RECONNECTING、OFFLINE、"
"IDLE 五态（图4）：令牌失效进入重认证，连接异常进入重建（关闭→敲门→连接→握手→重登），连续失败超阈值转"
"OFFLINE。重连退避采用 d = min(base·2^(n-1), 30 s) 并叠加 ±20% 抖动以抑制重连风暴；心跳回码为 3 时不"
"触发退避。模块采用“一会话一 gate”的串行化模型与递归锁，保证密钥、序列号与状态机的线程安全。",
first_indent=21)
add_fig(os.path.join(FIGDIR,"fig4.png"), "图4  会话治理状态机（qc_keeper，一会话一 gate）")
add_para(
"推送失败（如服务端不可达）时，客户端自动退化为本地 mock 回放，保证 UI 不被阻塞；C# 侧经 "
"[UnmanagedCallersOnly] 回调 + GCHandle 固定 + DispatcherQueue 编组，确保所有推送回调在 UI 线程安全执行，"
"绝不在原生线程直接触碰 XAML 界面对象。", first_indent=21, space_after=10)

H1("6  试点验证与效果")
add_para(
"系统在 Linux 测试虚拟机（具备真实 nftables 环境，可完整复现端口隐身→敲门→放行→可达链路）与 Windows "
"客户端上完成双端验证。端到端联调脚本 e2e_m3、e2e_m4、e2e_m5 覆盖登录闭环、业务查询、业务面、会话治理"
"与实时推送五类场景，结果全部通过（ALL PASS）。其中 M5 实时推送实测：单客户端订阅 2 台车辆，在 8~25 s "
"收听窗口内收到轨迹帧 47 条（两种车型各 15/32 帧）、报警 6 条；执行 SUB_DELTA REMOVE 后目标车辆轨迹停止"
"下发；pushd 侧记录会话建立 1 次、订阅更新 1 次，服务端佐证与客户端断言一致。C# 客户端以 .NET 10 构建，"
"dotnet build 零警告零错误，NativeAlarm 结构体 272 B 与内核自检对齐。", first_indent=21)
add_para(
"从暴露面收敛效果看，系统在公网仅暴露经 SPA 敲门后才动态放行的端口，未开放任何 Web 服务；帧级 AAD + "
"16 B GCM 标签使包头篡改即时可检；前向滑动窗口 + 限流显著抬高在线攻击门槛。上述指标表明，该架构在"
"“抗扫描、抗重放、国密合规”三点核心目标上达到设计预期。", first_indent=21, space_after=10)

H1("7  局限与展望")
add_para(
"受试点条件限制，本文工作仍存在以下局限，需在下阶段明确与完善：（1）当前为实验室原型，尚未通过正式"
"的等保三级测评与商用密码应用安全性评估，合规结论应定性为“设计对标”而非“已通过”；（2）knockd 运行"
"仍需 CAP_NET_ADMIN，非 root 降权尚未落地；bizd 的 seccomp 沙箱默认未启用；（3）动态口令（OTP）服务端"
"在联调阶段仅支持可选固定串，未接入真实 TOTP 分发体系；明文口令仅用于联调，不合规，生产须由凭据管理"
"系统接管；（4）单页返回上限 100 条为业务策略值，TLV 长度上限已扩至 4MiB，后续仍需结合分页与"
"分片控制大结果集的内存与带宽开销；（5）工作量证明（PoW）抗 DoS、q_chan 帧长上限、Redis 横向扩容、视频类业务（M6）与"
"正式登录对话框等仍在路线图中。后续将推进正式测评，并把 SPA+国密通道的改造经验沉淀为油气行业可复制的"
"暴露面治理基线。", first_indent=21, space_after=10)

H1("8  结论")
add_para(
"本文针对护网常态化下油气运维系统公网暴露面过大的问题，提出以 C/S 原生架构替代 Web 管理端、并以国密"
"SM2/SM3/SM4 实现全链路合规通信的重构方案。通过服务端三进程最小权限隔离、SPA 端口隐身、SM4-GCM 认证"
"加密通道、前向抗重放窗口与复合身份鉴别，系统在公网暴露条件下具备抗扫描、抗重放与国密合规能力；三端"
"复用的纯 C 通信内核与 ABI 版本门面保障了跨端一致性与长期可维护性；独立的实时推送栈满足了轨迹与报警"
"的实时性需求。试点验证与双端联调结果表明方案可行，可为油气行业关键信息基础设施的暴露面治理与密评"
"改造提供工程参考。", first_indent=21, space_after=12)

# ===================== 参考文献 =====================
add_para("参考文献", size=12, bold=True, font="黑体", space_after=6)
refs = [
 ("[1] 全国信息安全标准化技术委员会. GB/T 22239—2019 信息安全技术 网络安全等级保护基本要求[S]. 北京: 中国标准出版社, 2019.",
  "[1] Standardization Administration of China. GB/T 22239—2019 Information security technology — Baseline for classified protection of cybersecurity[S]. Beijing: China Standards Press, 2019."),
 ("[2] 全国信息安全标准化技术委员会. GB/T 39786—2021 信息安全技术 信息系统密码应用基本要求[S]. 北京: 中国标准出版社, 2021.",
  "[2] Standardization Administration of China. GB/T 39786—2021 Information security technology — Basic requirements for cryptography application of information system[S]. Beijing: China Standards Press, 2021."),
 ("[3] 国家密码管理局. GM/T 0002—2012 SM4 分组密码算法[S]. 北京, 2012.",
  "[3] State Cryptography Administration. GM/T 0002—2012 SM4 block cipher algorithm[S]. Beijing, 2012."),
 ("[4] 国家密码管理局. GM/T 0003—2012 SM2 椭圆曲线公钥密码算法[S]. 北京, 2012.",
  "[4] State Cryptography Administration. GM/T 0003—2012 SM2 elliptic curve public key cryptographic algorithm[S]. Beijing, 2012."),
 ("[5] 国家密码管理局. GM/T 0004—2012 SM3 密码杂凑算法[S]. 北京, 2012.",
  "[5] State Cryptography Administration. GM/T 0004—2012 SM3 cryptographic hash algorithm[S]. Beijing, 2012."),
 ("[6] 全国信息安全标准化技术委员会. GB/T 38636—2016 信息安全技术 传输层密码协议(TLCP)[S]. 北京: 中国标准出版社, 2016.",
  "[6] Standardization Administration of China. GB/T 38636—2016 Information security technology — Transport layer cryptography protocol (TLCP)[S]. Beijing: China Standards Press, 2016."),
 ("[7] ROSELL S, et al. NIST SP 800-207 Zero Trust Architecture[R]. NIST, 2020.",
  "[7] ROSELL S, et al. NIST SP 800-207 Zero Trust Architecture[R]. NIST, 2020."),
 ("[8] 全国信息安全标准化技术委员会. GB/T 7714—2015 信息与文献 参考文献著录规则[S]. 北京: 中国标准出版社, 2015.",
  "[8] Standardization Administration of China. GB/T 7714—2015 Information and documentation — Rules for bibliographic references and citations to information resources[S]. Beijing: China Standards Press, 2015."),
 ("[9] OWASP Foundation. OWASP Top 10—2021 The Ten Most Critical Web Application Security Risks[R]. OWASP Foundation, 2021.",
  "[9] OWASP Foundation. OWASP Top 10—2021 The Ten Most Critical Web Application Security Risks[R]. OWASP Foundation, 2021."),
]
for cn, en in refs:
    add_para(cn, size=9, space_after=2)
    add_para(en, size=8.5, space_after=4, font="Times New Roman")

# ===================== 基金项目与作者简介 =====================
add_para("基金项目：", size=10.5, bold=True, space_after=2)
add_para("【请在此处填写：项目级别、名称与编号，如“中国石油××科技项目（编号：×××）”】", size=9.5, space_after=8)
add_para("作者简介：", size=10.5, bold=True, space_after=2)
add_para("【第一作者】姓名（出生年—），性别，毕业院校专业及时间，最高学位，技术职称/职务，"
         "从事专业或研究方向，邮箱；单位地址与联系方式。", size=9.5, space_after=4)
add_para("【通信作者（如有）】……（同上格式）。", size=9.5, space_after=4)
add_para("收稿日期：【由编辑部填写】　　DOI：【由编辑部填写】", size=9, space_after=2)

doc.save(OUT)
print("saved:", OUT)
