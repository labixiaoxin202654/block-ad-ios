import SwiftUI
import SafariServices

struct RuleItem: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
}

let ruleItems: [RuleItem] = [
    .init(name: "穿山甲 Pangle", detail: "pangolin / pglstatp-toutiao（字节系：红果、抖音、番茄）"),
    .init(name: "广告素材签名域", detail: "-ad-sign.byteimg.com"),
    .init(name: "广告视频本体", detail: "-ad.qznovelvod.com（正片 reading-video 不误伤）"),
    .init(name: "字节广告接口", detail: "ads*-normal*.zijieapi.com / snssdk 广告子域"),
    .init(name: "优量汇 GDT", detail: "gdt.qq.com / pgdt.gtimg.cn（腾讯系）"),
    .init(name: "快手广告", detail: "ad.kuaishou.com / kwad"),
    .init(name: "百度广告", detail: "ad.baidu.com / union / cpro"),
    .init(name: "海外广告 SDK", detail: "Sigmob / Mintegral / Unity / AppLovin / IronSource"),
    .init(name: "埋点上报", detail: "mon.toutiaocloud / applog.fqnovel.com"),
]

struct ContentView: View {
    @AppStorage("protectionOn") private var protectionOn = true
    @AppStorage("dnsProfileURL") private var dnsProfileURL = ""
    @State private var blockerState = "未检测"
    @State private var showRules = false
    @State private var showDNS = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 大开关
                    VStack(spacing: 16) {
                        Toggle("", isOn: $protectionOn)
                            .labelsHidden()
                            .scaleEffect(1.8)
                            .tint(.green)
                            .padding(.vertical, 12)
                        Text(protectionOn ? "防护已开启" : "防护已关闭")
                            .font(.title2.bold())
                        Text(protectionOn ? "防护运行中 · 智能拦截与防跟踪" : "打开开关开启防护")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(28)
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 24))

                    HStack(spacing: 16) {
                        statusCard(icon: "shield.fill", title: "防护", value: protectionOn ? "已生效" : "已关闭")
                        statusCard(icon: "cpu", title: "引擎", value: blockerState)
                    }

                    // 配置文件卡
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("配置文件", systemImage: "square.stack.3d.up.fill").bold()
                            Spacer()
                            Button("重置") { dnsProfileURL = "" }.foregroundStyle(.red)
                        }
                        Divider()
                        Text("加密 DNS 去广告（全 App 拦截靠它）").bold()
                        Text("装上描述文件后，红果等 App 的开屏/插播广告在 DNS 层被拦。App 本身只拦 Safari 网页广告。")
                            .font(.footnote).foregroundStyle(.secondary)
                        Button {
                            showDNS = true
                        } label: {
                            Label("安装 / 同步", systemImage: "arrow.triangle.2.circlepath")
                                .frame(maxWidth: .infinity).padding(10)
                                .background(.green, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white).bold()
                        }
                    }
                    .padding(20)
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 24))

                    Button {
                        openSafariSettingsGuide()
                    } label: {
                        Label("开启 Safari 内容拦截器", systemImage: "safari.fill")
                            .frame(maxWidth: .infinity).padding(14)
                            .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.white).bold()
                    }
                    Text("路径：设置 → Safari 浏览器 → 扩展 → 打开「Block Ad 拦截器」")
                        .font(.footnote).foregroundStyle(.secondary)

                    Button { showRules = true } label: {
                        Label("查看拦截规则（\(ruleItems.count) 组）", systemImage: "list.bullet")
                            .frame(maxWidth: .infinity).padding(14)
                            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
                    }

                    Text("说明：看广告解锁/领金币类广告走内容接口，任何拦截都拦不了，拦了也拿不到奖励。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("Block Ad")
            .onAppear { refreshBlockerState() }
            .sheet(isPresented: $showRules) {
                NavigationStack {
                    List(ruleItems) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name).bold()
                            Text(item.detail).font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    .navigationTitle("拦截规则")
                }
            }
            .sheet(isPresented: $showDNS) {
                NavigationStack {
                    Form {
                        Section("描述文件地址") {
                            TextField("https://…/dns.mobileconfig", text: $dnsProfileURL)
                                .keyboardType(.URL).autocapitalization(.none)
                            Text("填入你的加密 DNS 描述文件链接，点下面按钮用 Safari 打开安装。")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        Section {
                            Button("用 Safari 打开并安装") {
                                if let url = URL(string: dnsProfileURL), url.scheme == "https" {
                                    UIApplication.shared.open(url)
                                }
                            }.disabled(URL(string: dnsProfileURL)?.scheme != "https")
                        }
                    }
                    .navigationTitle("加密 DNS")
                }
            }
        }
    }

    func statusCard(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(.green)
                .padding(10).background(.green.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading) {
                Text(title).font(.footnote).foregroundStyle(.secondary)
                Text(value).bold()
            }
            Spacer()
        }
        .padding(16)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 20))
    }

    func refreshBlockerState() {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: "com.labixiaoxin.blockad.blocker") { state, _ in
            DispatchQueue.main.async {
                blockerState = (state?.isEnabled == true) ? "正常" : "未开启"
            }
        }
    }

    func openSafariSettingsGuide() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
